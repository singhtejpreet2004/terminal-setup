# 07 Neovim

```sh
./install.sh --only nvim
nvim --headless "+lua io.write(LazyVim and 'READY' or 'NO')" +qa
ls ~/.local/share/nvim/mason/packages | wc -l
nvim --headless "+Lazy! load nvim-treesitter" "+lua require('nvim-treesitter').install(LazyVim.opts('nvim-treesitter').ensure_installed):wait(300000)" +qa
ls ~/.local/share/nvim/site/parser | wc -l
```

This takes a while; use a long timeout. The pinned plugins were tested with Neovim 0.12.6 and 0.13.0.

**Pass:** prints `READY` with no error, at least 17 tools and at least 25 parsers.

**If it fails**
- Read `ts-nvim.log` and `ts-mason.log` in `$TMPDIR`.
- Never run `:Lazy sync` or `:Lazy update` to fix it; that leaves the tested versions. Use `:Lazy restore`.
- Old plugin data from another Neovim setup: move `~/.local/share/nvim` to `~/.local/share/nvim.old` (don't delete it), rerun, and mention it in the report.
- Keep both version numbers in `lazyvim.json`. Removing them changes the file picker and explorer.
