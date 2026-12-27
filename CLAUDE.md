# terminal-setup: instructions for Claude Code

You are on a Mac that should get the terminal setup in this repo. When the user says "follow CLAUDE.md" (or similar), do the files in `steps/` in number order, `00` to `09`.

## Rules
1. Read a step file fully before running it. Run its commands, then its pass check. Don't start the next step until the check passes.
2. If a check fails, use the step's "If it fails" section. If that doesn't solve it, stop and show the user the exact error.
3. `install.sh` makes every change and backs up what it replaces. Don't hand-edit or overwrite the user's dotfiles in its place.
4. Do not run the real install before the user has approved the dry run in step `01`.
5. Steps marked **USER** need the person. Ask, then wait for the answer.
6. Never print, copy or commit tokens, keys, company settings or `~/.zshrc.local`. This repo is **public**: don't commit or push from this computer unless the user asks.
7. Don't run `sudo`, change company security settings, or work around a blocked install. Report it.
8. Rerunning any stage is safe: files that already match are left alone.

## If commands are blocked by the sandbox
The installer writes to the home folder and downloads from GitHub and Homebrew. If the sandbox blocks a command ("Operation not permitted", or a network or certificate error), don't look for another route. Ask the user to run the same command themselves by typing it with a leading `!`, for example `! ./install.sh --only shell`, then continue from its output.

## Useful commands
- `./install.sh --dry-run`: show changes only
- `./install.sh --only <stage>[,<stage>]`: stages are preflight, packages, plugins, shell, git, ghostty, yazi, nvim, claude, keys, thefuck
- `./verify.sh`: read-only checks
- `./install.sh --list-backups` and `./install.sh --restore <stamp>`: undo one run

Each `--only` run that changes files makes its own backup stamp. Keep a list and include it in the final report.
