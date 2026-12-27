# 07 Neovim

```sh
./install.sh --only nvim
nvim --headless "+lua io.write(LazyVim and 'READY' or 'NO')" +qa
ls ~/.local/share/nvim/mason/packages | wc -l
```

This takes a while; use a long timeout. The pinned plugins were tested with Neovim 0.12.6 and 0.13.0.

**Pass:** prints `READY` with no error, and at least 17 tools.

**USER:** open `nvim` once and wait for the parser installs at the bottom to finish. Then `:q`.

**If it fails**
- Read `ts-nvim.log` and `ts-mason.log` in `$TMPDIR`.
- Never run `:Lazy sync` or `:Lazy update` to fix it; that leaves the tested versions. Use `:Lazy restore`.
- Old plugin data from another Neovim setup: with the user's OK, move `~/.local/share/nvim` aside and rerun.
- Keep both version numbers in `lazyvim.json`. Removing them changes the file picker and explorer.
