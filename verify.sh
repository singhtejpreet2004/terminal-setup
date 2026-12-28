#!/bin/bash
# Read-only check of the installed setup. Exits 1 if anything FAILs.
REPO=$(cd "$(dirname "$0")" && pwd -P); F=0
t() { local n=$1; shift; if "$@" >/dev/null 2>&1; then echo "PASS  $n"; else echo "FAIL  $n"; F=$((F+1)); fi; }
note() { echo "NOTE  $*"; }
same() { cmp -s "$REPO/$1" "$HOME/$2"; }

for c in fzf fd rg bat eza zoxide vivid jq gh delta lazygit yazi ya glow hexyl mediainfo nvim tree-sitter node; do t "command: $c" command -v $c; done
while read -r p r s; do case $p in ''|\#*) continue ;; esac; t "plugin: $r" test -e "$HOME/.oh-my-zsh/$p/.git"; done < "$REPO/versions.lock"
t "zsh-abbr submodule" test -e "$HOME/.oh-my-zsh/custom/plugins/zsh-abbr/zsh-job-queue/zsh-job-queue.zsh"
t ".zshrc installed" same home/zshrc .zshrc
for f in .zshrc .p10k.zsh .zshrc.local .config/zsh/dev-files.zsh .config/zsh/dev-tools.zsh .config/zsh/dev-search.zsh .config/zsh/dev-keys.zsh; do t "syntax: ~/$f" zsh -n "$HOME/$f"; done
loads() { local o; o=$(zsh -ic 'whence -w ls ll y ff fif fcd z >/dev/null && [[ -n $LS_COLORS && $EDITOR == nvim ]] && print READY' </dev/null 2>/dev/null); case $o in *READY*) ;; *) return 1 ;; esac; }
t "interactive zsh loads everything" loads
grep -q "^ *os_icon" "$HOME/.p10k.zsh" 2>/dev/null || note "prompt additions from steps/09-prompt.md are not applied"
t "abbreviations file" same config/zsh-abbr/user-abbreviations .config/zsh-abbr/user-abbreviations
t "cheatsheet" test -r "$HOME/.config/terminal-setup/CHEATSHEET.md"
t "git uses delta" sh -c '[ "$(git config --global --includes core.pager)" = delta ]'
[ -n "$(git config --global --includes user.email)" ] || note "Git name and email are not set yet"
G=/Applications/Ghostty.app/Contents/MacOS/ghostty; C="$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
t "Ghostty config installed" test -r "$C"
if [ -x $G ]; then
  t "Ghostty accepts the config" $G +validate-config --config-file="$C"
  t "Ghostty sees the Meslo font" sh -c "$G +list-fonts | grep -q 'MesloLGS Nerd Font Mono'"
else note "Ghostty app not found, config not validated"; fi
for p in full-border git smart-enter smart-filter chmod toggle-pane jump-to-char piper mount diff; do t "yazi plugin: $p" test -d "$HOME/.config/yazi/plugins/$p.yazi"; done
t "yazi theme" test -d "$HOME/.config/yazi/flavors/tokyo-night.yazi"
t "Neovim config" test -r "$HOME/.config/nvim/lazyvim.json"
nv() { local o; o=$(nvim --headless "+lua io.write(LazyVim and 'READY' or 'NO')" +qa 2>&1 </dev/null); [ "$o" = READY ]; }
t "Neovim starts cleanly with LazyVim" nv
n=$(ls "$HOME/.local/share/nvim/mason/packages" 2>/dev/null | wc -l | tr -d ' ')
t "Neovim language tools ($n of 17)" test "$n" -ge 17
t "status line set in Claude settings" jq -e '.statusLine.command=="~/.claude/statusline.sh"' "$HOME/.claude/settings.json"
bar() { local o; o=$(printf '{"model":{"display_name":"TestModel"},"effort":{"level":"medium"},"session_id":"verify","rate_limits":{"five_hour":{"used_percentage":12},"seven_day":{"used_percentage":85}},"workspace":{"current_dir":"%s"}}' "$HOME" | "$HOME/.claude/statusline.sh"); case $o in *TestModel*medium*12%*85%*) ;; *) return 1 ;; esac; }
t "status line renders" bar
if command -v thefuck >/dev/null; then t "thefuck" thefuck --alias; else note "thefuck not installed (optional)"; fi
echo; if [ $F = 0 ]; then echo "All checks passed."; cat "$REPO/scripts/credits.txt"; else echo "$F check(s) failed."; exit 1; fi
