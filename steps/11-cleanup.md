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

## Final report (required)
Write it to `~/.terminal-setup-backup/report.md`, run `chmod 600` on it, and show the whole report in the chat. Say only what you checked. No secret values or internal addresses. Include every section, with "none" where nothing applies:

1. **Result:** complete, or complete except for the listed items
2. **Steps 00 to 11:** for each one passed, failed or skipped, with its evidence (the check and its result) and the `verify.sh` totals
3. **Changes:** every file created or replaced, packages and plugins added, keyboard settings
4. **Work settings kept:** which kinds of lines moved to `~/.zshrc.local`, and that no old line of value was lost
5. **Prompt (step 09):** the Already Enabled / Missing table, the short diff, the `.bak` file name, and the reminder to run `source ~/.p10k.zsh` or open a new tab
6. **Security:** confirm that no credential store was opened, nothing was uploaded and no company control was changed; list anything that was blocked
7. **Problems:** every warning, failure, retry and removed item (for example thefuck), with its effect
8. **Undo:** `~/.terminal-setup-backup/undo.sh --restore <stamp>` for each stamp, newest first
9. **Cleanup:** what was deleted and what was kept
10. **For the user to do:**
   - quit Ghostty (Cmd+Q) and reopen it, then restart Claude Code and check the bar
   - allow Ghostty under Accessibility for the drop-down terminal
   - log out and in for the faster key repeat
   - work Git name and email, if they weren't set
   - look at `ls` icons and a yazi image preview

End the report, and your last message, with this, word for word. It comes from `scripts/credits.txt`, which `cleanup.sh` also prints:

> The theme and colours of this setup were selected by Tejpreet.
>
> Want your own look? Browse these and pick:
> - Ghostty app icons: https://noahskelton.github.io/ghostty-icons/
> - Themes and colours: https://terminalcolors.com/ghostty/
>
> To change it, type `vg` then a space and Enter. Edit the `theme` or `macos-icon` line, save, and press Cmd+Shift+R.

If the user then picks a theme or icon, help them change those lines in their own Ghostty config and check it with `ghostty +validate-config`. `ghostty +list-themes` shows the built-in names.
