# 01 Dry run

```sh
./install.sh --dry-run
```

Then read the current `~/.zshrc`, `~/.zprofile` and `~/.gitconfig`, if they exist. Note the lines that matter on this computer: company PATH entries, proxies, certificates, work aliases, tool setup lines. Step 03 moves them into `~/.zshrc.local`. Mask any secret values you show.

Tell the user in a few lines what will be replaced and which lines you will keep, then continue without waiting. Everything replaced is backed up.

**Pass:** the dry run ends with "change(s) would be made" and prints no `FAILED`.
