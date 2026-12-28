# terminal-setup

A ready-made macOS terminal: Ghostty, zsh with Powerlevel10k, fuzzy search, the yazi file manager, Neovim (LazyVim) and a Claude Code status line that shows folder, branch, model, effort and usage. Theme and colours selected by Tejpreet.

## Start here

You need a Mac with Apple Silicon (M1 or newer), an administrator password, and a Claude account.

**1. Open the Terminal app and paste this.** It installs what you don't have yet, in the right order: Homebrew first, then Ghostty, then Claude Code. Then it downloads this repo. It doesn't change your settings.

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/singhtejpreet2004/terminal-setup/main/bootstrap.sh)"
```

You can [read the script](bootstrap.sh) first. On a company laptop, check that you're allowed to install Homebrew.

**2. Open Ghostty, start Claude Code and sign in with your own account.**

```sh
cd ~/terminal-setup && ~/.local/bin/claude
```

If that says there is no such file, use `claude` alone.

**3. Tell Claude:**

> Read CLAUDE.md fully and follow it from start to finish.

It shows what will change, backs up your files, installs, extends the prompt, tests, deletes the download and gives you a full report. Stay nearby at first for permission questions.

**Without Claude Code**, after step 1:

```sh
cd ~/terminal-setup
./install.sh --dry-run   # see what would change
./install.sh             # install
./verify.sh              # check
./scripts/cleanup.sh     # optional: shows how to delete the download
```

Then open a new Ghostty window and type `cheat`, a space and Enter for the shortcuts.

## Installing things yourself

Install [Homebrew](https://brew.sh) first; it also brings Git. Then:

```sh
brew install --cask ghostty
curl -fsSL https://claude.ai/install.sh | bash
git clone https://github.com/singhtejpreet2004/terminal-setup.git ~/terminal-setup
```

## Only want the Ghostty look?

The settings are in [`config/ghostty/config.ghostty`](config/ghostty/config.ghostty): Tokyo Night theme, slightly see-through window, retro icon, Meslo font and the shortcuts. Back up your own file, then:

```sh
brew install --cask font-meslo-lg-nerd-font
cd ~/terminal-setup && ./install.sh --only ghostty
```

## Pick your own look

- Ghostty app icons: https://noahskelton.github.io/ghostty-icons/
- Themes and colours: https://terminalcolors.com/ghostty/

Type `vg`, a space and Enter to open the Ghostty config. Change the `theme` or `macos-icon` line, save, and press Cmd+Shift+R. `ghostty +list-themes` shows the built-in themes.

## What changes for you

- Your `~/.zshrc`, `~/.p10k.zsh`, Ghostty, Neovim and yazi settings are replaced. The old ones go to `~/.terminal-setup-backup/` first. Undo a run with `./install.sh --restore <stamp>`, or `~/.terminal-setup-backup/undo.sh` after the download is deleted.
- Your Git and Claude Code settings are kept. Git gets nicer diffs, and `git pull` rebases unless you've set it otherwise. Git name and email are yours to set.
- Short words expand when you press space: `gs` becomes `git status`, `cat` becomes `bat`, `cc` becomes `claude`.
- Keyboard repeat gets faster. Skip that with `./install.sh --skip keys`.
- Existing Oh My Zsh, Powerlevel10k and plugin folders are kept as they are.
- Put anything private or specific to one computer in `~/.zshrc.local`. This repo is public.

## Layout

`bootstrap.sh` gets a new Mac ready. `home/` and `config/` hold the settings, `claude/` the status line, `steps/` the instructions for Claude Code, and `docs/CHEATSHEET.md` the shortcuts. `versions.lock` pins the shell plugins and `lazy-lock.json` the Neovim plugins; Homebrew installs current versions. `scripts/scan.sh` looks for private data before a push.

`config/nvim` is based on the [LazyVim starter](https://github.com/LazyVim/starter) (Apache 2.0, licence included).
