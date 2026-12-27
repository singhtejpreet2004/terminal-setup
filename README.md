# terminal-setup

My macOS terminal: Ghostty, zsh with Powerlevel10k, fzf search, yazi, LazyVim and a Claude Code status line that shows folder, branch, model, effort and usage.

## Install

Needs macOS on Apple Silicon, [Homebrew](https://brew.sh) and [Ghostty](https://ghostty.org).

**With Claude Code (recommended):** run `claude` in your home folder and paste:

> Clone https://github.com/singhtejpreet2004/terminal-setup.git into ~/terminal-setup, read its CLAUDE.md and follow it from start to finish.

It installs, extends the prompt (`steps/09-prompt.md`), tests, deletes the clone and then reports.

**By hand:**

```sh
git clone https://github.com/singhtejpreet2004/terminal-setup.git ~/terminal-setup
cd ~/terminal-setup
./install.sh --dry-run   # see what would change
./install.sh             # install
./verify.sh              # check
./scripts/cleanup.sh     # optional: shows how to delete the clone
```

Then open a new Ghostty window and type `cheat` for the shortcuts.

## Good to know

- Files that get replaced are copied to `~/.terminal-setup-backup/` first. Undo a run with `./install.sh --restore <stamp>`.
- Existing Oh My Zsh, Powerlevel10k and plugin folders are kept as they are.
- Git name and email are not set for you. Existing Git and Claude Code settings are kept; only the status line and theme are set in Claude Code.
- Put anything specific to one computer in `~/.zshrc.local`. This repo is public.
- `versions.lock` pins the shell plugins and `lazy-lock.json` the Neovim plugins. Homebrew installs current versions.

## Layout

`home/` and `config/` hold the settings, `claude/` the status line, `steps/` the instructions for Claude Code, and `docs/CHEATSHEET.md` the shortcuts. `scripts/scan.sh` looks for private data before a push.

`config/nvim` is based on the [LazyVim starter](https://github.com/LazyVim/starter) (Apache 2.0, licence included).
