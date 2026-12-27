# terminal-setup: instructions for Claude Code

You are on a Mac that should get the terminal setup in this repo. When the user says "follow CLAUDE.md" (or similar), do **all** the work yourself: the files in `steps/` in number order, `00` to `11`. Download what is needed, put every file in its place with the installer, run the commands, test, clean up and report.

Order: base setup (`00` to `08`), then the additional prompt work (`09`), then the full test (`10`), then cleanup and report (`11`). Step `09` comes on top of the base setup and is not optional.

## Keep going until it is finished
- Don't stop between steps, ask "shall I continue?", or hand commands to the user that you can run. The user asked for the whole setup, including replacing the listed config files (each is backed up first) and deleting this clone at the end.
- You are finished only when every step's pass check has passed, `./verify.sh` prints `All checks passed.`, step `11` has deleted the clone, and you have given the final report.
- Items marked **USER** need a person (a password, a macOS permission, looking at the screen). Don't wait for them. Collect them and put them in the final report.
- Stop early only if nothing more can be done without the user: developer tools or Homebrew missing, a company policy block, a refused permission, or a failure that the step's "If it fails" section doesn't solve. First finish every step that doesn't depend on the blocker, then report the exact error and what is left. In that case keep the clone.

## Rules
1. Read a step file fully before running it. Run its commands, then its pass check, and fix failures before moving on.
2. `install.sh` makes the changes and backs up what it replaces. Don't hand-edit or overwrite the user's dotfiles in its place. The two exceptions are `~/.zshrc.local` (step `03`) and `~/.p10k.zsh` (step `09`, with its own backup).
3. Never print, copy or commit tokens, keys, company settings or `~/.zshrc.local`. This repo is **public**: don't commit or push from this computer.
4. Don't run `sudo`, change company security settings, or work around a blocked install.
5. Report honestly: a skipped or failed item is listed as skipped or failed.
6. Rerunning any stage is safe: files that already match are left alone. After step `09`, don't rerun the `shell` stage: it would undo the prompt changes.

## If the sandbox blocks a command
The installer writes to the home folder and downloads from GitHub and Homebrew. If the sandbox blocks it ("Operation not permitted", or a network or certificate error), rerun the same command outside the sandbox through the normal permission prompt. If that is refused, ask the user to type it with a leading `!`, for example `! ./install.sh --only shell`, and continue from its output.

## Useful commands
- `./install.sh --dry-run`: show changes only
- `./install.sh --only <stage>[,<stage>]`: stages are preflight, packages, plugins, shell, git, ghostty, yazi, nvim, claude, keys, thefuck
- `./verify.sh`: read-only checks
- `./install.sh --list-backups` and `./install.sh --restore <stamp>`: undo one run

Each run that replaces files makes its own backup stamp. Keep a list for the final report.
