# 01 Dry run and approval

```sh
./install.sh --dry-run
```

Then read the current `~/.zshrc`, `~/.zprofile` and `~/.gitconfig`, if they exist. Look for lines that matter on this computer: company PATH entries, proxies, certificates, work aliases, tool setup lines. Mask any secret values you show.

**USER:** in plain words, list what will be replaced, what will be added, and the lines you plan to move into `~/.zshrc.local`. Ask for approval.

**Pass:** the dry run ends with "change(s) would be made", and the user has approved.
