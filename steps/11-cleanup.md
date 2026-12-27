# 11 Clean up and report

Only start this when `./verify.sh` prints `All checks passed.` and the lines from step 01 are in `~/.zshrc.local`.

First collect what the report needs: `./install.sh --list-backups`, warnings, and the **USER** items. Then, from inside the clone:

```sh
./scripts/cleanup.sh
R=$(pwd -P); cd ~ && "$R/scripts/cleanup.sh" --yes
```

The first command only shows what would go. The second checks everything again, saves the undo command, and deletes this clone and the setup's log files. The installed settings are separate copies, so they keep working.

Don't delete anything else. In particular keep `~/.terminal-setup-backup`, which holds the user's old files, and `~/.p10k.zsh.bak.*`, and don't run `brew cleanup` or `brew autoremove`, which can remove things this setup didn't install.

**Pass:** it prints `Deleted <folder>`, and `zsh -ic 'whence -w ls y z; print loaded' </dev/null` still prints `loaded`.

**If it fails:** it says why under `NOT DELETED` and removes nothing. Fix that cause. If the clone holds changes that aren't in the repo, keep it and tell the user. Never force the deletion with `rm -rf`.

## Final report
1. What was installed and tested, with the `verify.sh` result
2. Anything skipped, failed or removed (for example thefuck)
3. The step 09 table, the short diff of `~/.p10k.zsh`, its `.bak` file name, and a reminder to run `source ~/.p10k.zsh` or open a new tab
4. Lines moved to `~/.zshrc.local`, without secret values
5. Undo: `~/.terminal-setup-backup/undo.sh --restore <stamp>`, with each stamp
6. What only the user can do:
   - quit Ghostty (Cmd+Q) and reopen it, then restart Claude Code and check the bar
   - allow Ghostty under Accessibility for the drop-down terminal
   - log out and in for the faster key repeat
   - work Git name and email, if they weren't set
   - look at `ls` icons and a yazi image preview
