#!/bin/bash
# terminal-setup installer (macOS). Works with the system bash 3.2.
#   ./install.sh --dry-run          show what would change; writes nothing
#   ./install.sh                    run every stage
#   ./install.sh --only shell,git   run only these stages
#   ./install.sh --skip keys        run everything except these
#   ./install.sh --list-backups     show backups
#   ./install.sh --restore <stamp>  put back the files a run replaced
# Files that differ are backed up to ~/.terminal-setup-backup/<stamp>/ before being replaced.
set -uo pipefail

REPO=$(cd "$(dirname "$0")" && pwd -P)
STAGES="preflight packages plugins shell git ghostty yazi nvim claude keys thefuck"
BACKUPS="$HOME/.terminal-setup-backup"
STAMP=$(date +%Y%m%d-%H%M%S)
BK="$BACKUPS/$STAMP"
OMZ="$HOME/.oh-my-zsh"
GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
MASON_TOOLS="bash-language-server docker-compose-language-service dockerfile-language-server hadolint json-lsp lua-language-server markdown-toc markdownlint-cli2 marksman pyright ruff shellcheck shfmt sqlfluff stylua taplo yaml-language-server"
DRY=0 ONLY="" SKIP="" RESTORE="" CHANGES=0 WARNINGS=0

say()  { printf '%s\n' "$*"; }
ok()   { say "  ok      $*"; }
warn() { say "  WARN    $*"; WARNINGS=$((WARNINGS+1)); }
die()  { say "  FAILED  $*" >&2; exit 1; }
chg()  { CHANGES=$((CHANGES+1)); if [ $DRY = 1 ]; then say "  would   $*"; else say "  change  $*"; fi; }
has()  { command -v "$1" >/dev/null 2>&1; }
usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case $1 in
    --dry-run) DRY=1 ;;
    --only|--skip|--restore) [ $# -ge 2 ] || { usage; exit 2; }
      case $1 in --only) ONLY=$2 ;; --skip) SKIP=$2 ;; --restore) RESTORE=$2 ;; esac; shift ;;
    --list-backups) ls -1 "$BACKUPS" 2>/dev/null | grep "^[0-9]" || say "no backups"; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) usage; exit 2 ;;
  esac
  shift
done
for s in $(printf '%s' "$ONLY,$SKIP" | tr ',' ' '); do
  case " $STAGES " in *" $s "*) ;; *) die "unknown stage '$s' (stages: $STAGES)" ;; esac
done

# ---- backups. manifest lines: replaced|created|default <TAB> name [<TAB> old value]
record() { mkdir -p "$BK" && chmod 700 "$BACKUPS" && printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}" >> "$BK/manifest" || die "cannot write the backup folder"; }
backup() {  # backup <path relative to HOME>; call just before changing it
  if [ -e "$HOME/$1" ] || [ -L "$HOME/$1" ]; then
    mkdir -p "$BK/files/$(dirname "$1")" && cp -Rp "$HOME/$1" "$BK/files/$1" || die "backup of ~/$1 failed; nothing was replaced"
    record replaced "$1"
  else
    record created "$1"
  fi
}

# Install a finished temp file. Replaces a symlink instead of writing through it, so a file managed elsewhere is never edited.
swap() {  # swap <temp file> <path relative to HOME>
  local dst="$HOME/$2" mode=644
  [ ! -e "$dst" ] || mode=$(stat -L -f %Lp "$dst")
  backup "$2"
  mkdir -p "$(dirname "$dst")" && cp "$1" "$dst.ts-new" && chmod "$mode" "$dst.ts-new" && mv -f "$dst.ts-new" "$dst" || die "could not write ~/$2"
  rm -f "$1"
}
append() {  # append <text> <path relative to HOME>
  local tmp; tmp=$(mktemp "${TMPDIR:-/tmp}/ts.XXXXXX") || die "could not create a temporary file"
  if [ -e "$HOME/$2" ]; then cat "$HOME/$2" > "$tmp" || die "could not read ~/$2"; [ -z "$(tail -c1 "$tmp")" ] || echo >> "$tmp"; fi
  printf '%s\n' "$1" >> "$tmp"; swap "$tmp" "$2"
}

put() {  # put <repo file> <path relative to HOME> [mode]
  local src="$REPO/$1" dst="$HOME/$2" mode=${3:-644}
  if [ -f "$dst" ] && cmp -s "$src" "$dst"; then ok "~/$2"; return; fi
  if [ -e "$dst" ]; then chg "~/$2 (replaced; old copy backed up)"; else chg "~/$2 (new)"; fi
  [ $DRY = 1 ] && return
  backup "$2"
  mkdir -p "$(dirname "$dst")" && cp "$src" "$dst.ts-new" && chmod "$mode" "$dst.ts-new" && mv -f "$dst.ts-new" "$dst" || die "could not write ~/$2"
}

if [ -n "$RESTORE" ]; then
  FROM="$BACKUPS/$RESTORE"
  [ -f "$FROM/manifest" ] || die "no backup '$RESTORE' (see --list-backups)"
  say "Restoring $RESTORE (current versions move to $FROM/after-$STAMP/)"
  while IFS=$'\t' read -r kind name old; do
    if [ "$kind" = default ]; then
      chg "keyboard setting $name -> ${old:-system default}"
      [ $DRY = 1 ] && continue
      if [ -n "$old" ]; then defaults write -g "$name" -int "$old"; else defaults delete -g "$name" 2>/dev/null; fi
      continue
    fi
    chg "~/$name ($kind -> undo)"
    [ $DRY = 1 ] && continue
    if [ -e "$HOME/$name" ] || [ -L "$HOME/$name" ]; then
      mkdir -p "$FROM/after-$STAMP/$(dirname "$name")" && mv "$HOME/$name" "$FROM/after-$STAMP/$name" || die "could not move ~/$name"
    fi
    if [ "$kind" = replaced ]; then
      mkdir -p "$(dirname "$HOME/$name")" && cp -Rp "$FROM/files/$name" "$HOME/$name" || die "could not restore ~/$name"
    fi
  done < "$FROM/manifest"
  say "Done. Brew packages and Oh My Zsh plugins were left installed."
  exit 0
fi

# ---- stages
have_ghostty() { [ -d "${TS_APPS:-/Applications}/Ghostty.app" ] || [ -d "$HOME/Applications/Ghostty.app" ]; }

stage_preflight() {
  [ "$(uname -s)" = Darwin ] || die "this installer is for macOS"
  xcode-select -p >/dev/null 2>&1 || die "Apple developer tools missing. Run: xcode-select --install"
  if ! has brew; then
    [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
    has brew || die "Homebrew not found. Install it from https://brew.sh, then rerun"
  fi
  ok "macOS $(sw_vers -productVersion) $(uname -m), developer tools, Homebrew at $(brew --prefix)"
  if have_ghostty; then ok "Ghostty"; else say "  note    Ghostty is not installed yet; the packages stage installs it"; fi
}

stage_packages() {
  # Not in the Brewfile: brew would fail on a Ghostty that was installed by hand.
  if ! have_ghostty; then
    chg "install Ghostty"
    [ $DRY = 1 ] || brew install --cask ghostty || die "Ghostty did not install; get it from https://ghostty.org/download and rerun"
  fi
  if brew bundle check --file="$REPO/Brewfile" --no-upgrade >/dev/null 2>&1; then ok "all Brewfile packages"; else
    chg "install missing packages:"
    brew bundle check --file="$REPO/Brewfile" --no-upgrade --verbose 2>/dev/null | grep '→' 
    if [ $DRY = 0 ]; then
      brew bundle install --file="$REPO/Brewfile" --no-upgrade || die "brew bundle failed; fix the package named above and rerun"
    fi
  fi
  local f n=0
  for f in "$HOME"/Library/Fonts/Meslo*NerdFont*; do
    [ -e "$f" ] && xattr -p com.apple.quarantine "$f" >/dev/null 2>&1 || continue
    n=$((n+1)); [ $DRY = 1 ] || xattr -d com.apple.quarantine "$f"
  done
  [ $n = 0 ] || chg "clear the download quarantine flag on $n Meslo font files"
}

stage_plugins() {
  local path repo sha dst tmp cur
  while read -r path repo sha; do
    case $path in ''|\#*) continue ;; esac
    dst="$OMZ/$path"; [ "$path" = . ] && dst="$OMZ"
    if [ -d "$dst" ] && [ -n "$(ls -A "$dst")" ]; then
      cur=$(git -C "$dst" rev-parse HEAD 2>/dev/null)
      if [ "$cur" = "$sha" ]; then ok "$repo"; else ok "$repo (already installed, keeping its version)"; fi
    else
      chg "clone $repo at $(printf %.7s "$sha")"
      [ $DRY = 1 ] && continue
      tmp="$dst.ts-new"; rm -rf "$tmp"; mkdir -p "$(dirname "$dst")"
      git clone -q --filter=blob:none "https://github.com/$repo.git" "$tmp" && git -C "$tmp" -c advice.detachedHead=false checkout -q "$sha" || die "could not clone $repo"
      if [ -d "$dst" ]; then rmdir "$dst" || die "$dst is in the way"; fi
      mv "$tmp" "$dst" || die "could not move $repo into place"
    fi
    if [ $DRY = 0 ] && [ -f "$dst/.gitmodules" ] && git -C "$dst" submodule status | grep -q '^-'; then
      chg "fetch submodules of $repo"
      git -C "$dst" submodule --quiet update --init --recursive || die "submodules of $repo failed"
    fi
  done < "$REPO/versions.lock"
  local share; share="$(brew --prefix)/share"
  if [ -n "$(find "$share" -maxdepth 0 -perm +022 2>/dev/null)" ]; then
    warn "$share is writable by other users, which slows zsh startup. Optional fix: chmod go-w $share"
  fi
}

stage_shell() {
  put home/zshrc .zshrc
  put home/p10k.zsh .p10k.zsh
  local f; for f in files tools search keys; do put "config/zsh/dev-$f.zsh" ".config/zsh/dev-$f.zsh"; done
  put config/zsh-abbr/user-abbreviations .config/zsh-abbr/user-abbreviations
  put docs/CHEATSHEET.md .config/terminal-setup/CHEATSHEET.md
  if [ -e "$HOME/.zshrc.local" ]; then ok "~/.zshrc.local (yours, untouched)"; else put home/zshrc.local.example .zshrc.local; fi
  if grep -qs 'brew shellenv' "$HOME/.zprofile"; then ok "~/.zprofile loads Homebrew"; else
    chg "~/.zprofile (add the Homebrew line)"
    [ $DRY = 1 ] || append "eval \"\$($(brew --prefix)/bin/brew shellenv)\"" .zprofile
  fi
}

stage_git() {
  has delta || [ $DRY = 1 ] || die "git-delta is missing; run the packages stage first or git paging would break"
  put home/gitconfig.shared .config/git/terminal-setup.gitconfig
  if git config --file "$HOME/.gitconfig" --get-all include.path 2>/dev/null | grep -qxF '~/.config/git/terminal-setup.gitconfig'; then ok "~/.gitconfig include"; else
    chg "~/.gitconfig (include added at the top, so your existing settings win)"
    if [ $DRY = 0 ]; then
      local tmp; tmp=$(mktemp "${TMPDIR:-/tmp}/ts.XXXXXX") || die "could not create a temporary file"
      { printf '[include]\n\tpath = ~/.config/git/terminal-setup.gitconfig\n'; [ ! -f "$HOME/.gitconfig" ] || cat "$HOME/.gitconfig"; } > "$tmp" || die "could not read ~/.gitconfig"
      git config --file "$tmp" --list >/dev/null || die "~/.gitconfig has a syntax error; left as it was"
      swap "$tmp" .gitconfig
    fi
  fi
  local line; line=$(cat "$REPO/config/git/ignore")
  if grep -qsxF "$line" "$HOME/.config/git/ignore"; then ok "~/.config/git/ignore"; else
    chg "~/.config/git/ignore (add $line)"
    [ $DRY = 1 ] || append "$line" .config/git/ignore
  fi
  [ -n "$(git config --global --includes user.email)" ] || warn 'no Git identity yet. Run: git config --global user.name "..." and git config --global user.email "..."'
}

stage_ghostty() {
  local rel="Library/Application Support/com.mitchellh.ghostty" old
  # Ghostty merges every config file it finds, so move other ones aside.
  for old in .config/ghostty/config .config/ghostty/config.ghostty "$rel/config"; do
    [ -f "$HOME/$old" ] || continue
    chg "~/$old (moved to the backup; Ghostty would merge it with the new config)"
    [ $DRY = 1 ] && continue
    backup "$old"; rm -f "$HOME/$old"
  done
  put config/ghostty/config.ghostty "$rel/config.ghostty"
  local g=/Applications/Ghostty.app/Contents/MacOS/ghostty
  [ -x "$g" ] || return 0
  if [ $DRY = 0 ]; then
    "$g" +validate-config --config-file="$GHOSTTY_DIR/config.ghostty" || die "Ghostty rejected the config (is Ghostty up to date?)"
    ok "Ghostty accepts the config"
  fi
}

stage_yazi() {
  local f; for f in yazi.toml keymap.toml theme.toml init.lua package.toml; do put "config/yazi/$f" ".config/yazi/$f"; done
  if [ -d "$HOME/.config/yazi/plugins/full-border.yazi" ] && [ -d "$HOME/.config/yazi/plugins/diff.yazi" ] && [ -d "$HOME/.config/yazi/flavors/tokyo-night.yazi" ]; then ok "yazi plugins"; else
    chg "download 10 yazi plugins and the Tokyo Night theme"
    if [ $DRY = 0 ]; then ya pkg install || die "ya pkg install failed; check the network and rerun with --only yazi"; fi
  fi
}

stage_nvim() {
  # lazy-lock.json and lazyvim.json change as you use Neovim, so they don't count as differences.
  if [ -d "$HOME/.config/nvim" ] && diff -rq -x lazy-lock.json -x lazyvim.json -x .git -x .claude "$REPO/config/nvim" "$HOME/.config/nvim" >/dev/null; then ok "~/.config/nvim"; else
    if [ -e "$HOME/.config/nvim" ]; then chg "~/.config/nvim (replaced; old folder backed up)"; else chg "~/.config/nvim (new)"; fi
    if [ $DRY = 0 ]; then
      backup .config/nvim; rm -rf "$HOME/.config/nvim"; mkdir -p "$HOME/.config"
      cp -R "$REPO/config/nvim" "$HOME/.config/nvim" || die "could not copy the Neovim config"
    fi
  fi
  local data="$HOME/.local/share/nvim" missing="" t
  if [ -d "$data/lazy/LazyVim" ]; then ok "Neovim plugins"; else
    chg "download the Neovim plugins at the locked versions"
    if [ $DRY = 0 ]; then
      # The first launch installs the plugins but rewrites the lock file with newer versions,
      # so put the lock file back and restore from it.
      nvim --headless +qa </dev/null >"${TMPDIR:-/tmp}/ts-nvim.log" 2>&1
      [ -d "$data/lazy/LazyVim" ] || die "plugin download failed; see ${TMPDIR:-/tmp}/ts-nvim.log"
      cp "$REPO/config/nvim/lazy-lock.json" "$REPO/config/nvim/lazyvim.json" "$HOME/.config/nvim/" || die "could not reset the lock file"
      nvim --headless "+Lazy! restore" +qa </dev/null >>"${TMPDIR:-/tmp}/ts-nvim.log" 2>&1
      local n c off=""
      while read -r n c; do
        [ "$(git -C "$data/lazy/$n" rev-parse HEAD 2>/dev/null)" = "$c" ] || off="$off $n"
      done < <(jq -r 'to_entries[] | "\(.key) \(.value.commit)"' "$REPO/config/nvim/lazy-lock.json")
      if [ -z "$off" ]; then ok "every plugin matches the lock file"; else warn "not at the locked version:$off (open nvim and run :Lazy restore)"; fi
    fi
  fi
  for t in $MASON_TOOLS; do [ -d "$data/mason/packages/$t" ] || missing="$missing $t"; done
  if [ -z "$missing" ]; then ok "17 Neovim language tools"; else
    chg "install Neovim language tools:$missing"
    if [ $DRY = 0 ]; then
      TS_TOOLS="$missing" nvim --headless "+Lazy! load mason.nvim" "+luafile $REPO/scripts/mason-install.lua" +qa </dev/null >"${TMPDIR:-/tmp}/ts-mason.log" 2>&1
      for t in $missing; do [ -d "$data/mason/packages/$t" ] || warn "$t not installed; open nvim and run :MasonInstall $t"; done
    fi
  fi
}

stage_claude() {
  put claude/statusline.sh .claude/statusline.sh 755
  local cur="$HOME/.claude/settings.json" tmp
  has jq || die "jq is missing; run the packages stage first"
  tmp=$(mktemp "${TMPDIR:-/tmp}/ts.XXXXXX") || die "could not create a temporary file"
  if [ -s "$cur" ]; then
    jq -s '.[0] * .[1]' "$cur" "$REPO/claude/settings.fragment.json" > "$tmp" 2>/dev/null || die "~/.claude/settings.json is not valid JSON; left as it was"
    if [ "$(jq -S . "$cur")" = "$(jq -S . "$tmp")" ]; then ok "~/.claude/settings.json"; rm -f "$tmp"; return; fi
    chg "~/.claude/settings.json (set statusLine and theme, keep everything else)"
  else
    cp "$REPO/claude/settings.fragment.json" "$tmp"; chg "~/.claude/settings.json (new)"
  fi
  if [ $DRY = 0 ]; then swap "$tmp" .claude/settings.json; else rm -f "$tmp"; fi
}

stage_keys() {
  local pair k v old
  for pair in KeyRepeat:2 InitialKeyRepeat:15; do
    k=${pair%:*} v=${pair#*:}; old=$(defaults read -g "$k" 2>/dev/null)
    if [ "$old" = "$v" ]; then ok "$k = $v"; continue; fi
    chg "$k: ${old:-default} -> $v (log out and in to apply)"
    [ $DRY = 1 ] || { record default "$k" "$old"; defaults write -g "$k" -int "$v" || warn "could not set $k"; }
  done
}

stage_thefuck() {  # optional: kept only if it really works here
  local mine=0 out
  if ! has thefuck; then
    chg "install thefuck, test it, and remove it again if it doesn't work"
    [ $DRY = 1 ] && return
    if ! brew install thefuck; then warn "thefuck would not install; skipped"; return; fi
    mine=1
  fi
  [ $DRY = 1 ] && { ok "thefuck installed"; return; }
  out=$(thefuck --yes git brnch 2>/dev/null </dev/null)
  if thefuck --alias >/dev/null 2>&1 && [ "$out" = "git branch" ]; then ok "thefuck corrected 'git brnch' to 'git branch'"; return; fi
  if [ $mine = 1 ]; then brew uninstall thefuck >/dev/null 2>&1; warn "thefuck failed its test and was removed; everything else is unaffected"
  else warn "thefuck is installed but failed its test"; fi
}

[ $DRY = 1 ] && say "DRY RUN: nothing will be changed"
for s in $STAGES; do
  if [ -n "$ONLY" ]; then case ",$ONLY," in *",$s,"*) ;; *) continue ;; esac; fi
  case ",$SKIP," in *",$s,"*) continue ;; esac
  say "[$s]"; "stage_$s"
done
say ""
if [ $DRY = 1 ]; then say "$CHANGES change(s) would be made, $WARNINGS warning(s)."
else
  say "$CHANGES change(s), $WARNINGS warning(s)."
  [ ! -d "$BK" ] || say "Backup: $BK   Undo: ./install.sh --restore $STAMP"
  say "Next: ./verify.sh, then open a new Ghostty window."
fi
exit 0
