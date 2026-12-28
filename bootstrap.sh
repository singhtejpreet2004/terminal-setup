#!/bin/bash
# Start here on a Mac that has nothing yet. Installs what is missing, in this order:
#   1. Homebrew (brings Apple's developer tools and git)   2. Ghostty   3. Claude Code
# then downloads this repo to ~/terminal-setup. Anything already installed is left alone.
# Run it in Terminal, as yourself (no sudo):
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/singhtejpreet2004/terminal-setup/main/bootstrap.sh)"
main() {
  set -u
  local brew=${TS_BREW:-/opt/homebrew/bin/brew} apps=${TS_APPS:-/Applications} dir="$HOME/terminal-setup" claude
  local url=https://github.com/singhtejpreet2004/terminal-setup.git
  say()  { printf '\n==> %s\n' "$*"; }
  stop() { printf '\nSTOPPED: %s\n' "$*" >&2; exit 1; }

  [ "$(uname -s)" = Darwin ] || stop "this setup is for macOS."
  [ "$(uname -m)" = arm64 ] || stop "this setup needs an Apple Silicon Mac (M1 or newer)."
  [ "$(id -u)" != 0 ] || stop "run this as yourself, without sudo."

  tmp=""  # not local: the exit trap needs it
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/ts-boot.XXXXXX") || stop "could not create a temporary folder."
  trap 'rm -rf "$tmp"' EXIT

  if [ -x "$brew" ]; then say "1/4 Homebrew is already installed"; else
    id -Gn | tr ' ' '\n' | grep -qx admin || stop "Homebrew needs an administrator account. Ask IT to install Homebrew, then run this again."
    say "1/4 Installing Homebrew. It asks for your Mac password; nothing shows while you type."
    curl -fsSL -o "$tmp/brew.sh" https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh || stop "could not download Homebrew."
    /bin/bash "$tmp/brew.sh" || stop "Homebrew did not install. Read the message above, then run this again."
    [ -x "$brew" ] || stop "Homebrew is not at $brew."
  fi
  eval "$("$brew" shellenv)"

  if [ -d "$apps/Ghostty.app" ] || [ -d "$HOME/Applications/Ghostty.app" ]; then say "2/4 Ghostty is already installed"; else
    say "2/4 Installing Ghostty"
    "$brew" install --cask ghostty || stop "Ghostty did not install. Get it from https://ghostty.org/download, then run this again."
  fi

  claude=$(command -v claude || true)
  [ -n "$claude" ] || [ ! -x "$HOME/.local/bin/claude" ] || claude="$HOME/.local/bin/claude"
  if [ -n "$claude" ]; then say "3/4 Claude Code is already installed"; else
    say "3/4 Installing Claude Code"
    curl -fsSL -o "$tmp/claude.sh" https://claude.ai/install.sh || stop "could not download Claude Code."
    /bin/bash "$tmp/claude.sh" || stop "Claude Code did not install. See https://code.claude.com/docs, then run this again."
    claude="$HOME/.local/bin/claude"
    [ -x "$claude" ] || stop "Claude Code is not at $claude."
  fi

  if [ -d "$dir/.git" ]; then
    say "4/4 Updating $dir"
    git -C "$dir" pull -q --ff-only || stop "$dir could not be updated. Move that folder aside and run this again."
  elif [ -e "$dir" ]; then stop "$dir already exists and is something else. Rename it, then run this again."
  else
    say "4/4 Downloading the setup to $dir"
    git clone -q "$url" "$dir" || stop "could not download $url"
  fi

  cat <<END

Ready. Nothing in your terminal settings has changed yet.

Next:
  1. Open Ghostty (in Applications).
  2. Paste this and sign in with your own Claude account:

       cd ~/terminal-setup && $claude

  3. Then tell Claude:

       Read CLAUDE.md fully and follow it from start to finish.

No Claude account? Run ./install.sh --dry-run and then ./install.sh in ~/terminal-setup instead.
END
}
main "$@"
