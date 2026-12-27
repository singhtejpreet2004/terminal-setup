# 10 Optional extras and full check

```sh
./install.sh --only keys,thefuck
./verify.sh
```

`keys` sets fast key repeat, which applies after logging out and in. `thefuck` is tested after install and removed if it doesn't work; that is not a failure.

**Pass:** `All checks passed.`

**USER (final report):** in a new Ghostty window, try:
- `cd ` then Tab: a list with previews
- Ctrl+R: history search
- `gs` then space: becomes `git status`
- `ls`, `y`, `ff`, `cheat`

If anything FAILs, fix it with that stage's step file and run `./verify.sh` again. Then go on to step 11.
