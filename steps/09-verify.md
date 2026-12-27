# 09 Optional extras and final check

```sh
./install.sh --only keys,thefuck
./verify.sh
```

`keys` sets fast key repeat, which applies after logging out and in. `thefuck` is tested after install and removed if it doesn't work; that is not a failure.

**Pass:** `All checks passed.`

**USER:** in a new Ghostty window, try:
- `cd ` then Tab: a list with previews
- Ctrl+R: history search
- `gs` then space: becomes `git status`
- `ls`, `y`, `ff`, `cheat`

Finish with a short report: what was installed, warnings, what moved to `~/.zshrc.local`, and each backup stamp with `./install.sh --restore <stamp>`.
