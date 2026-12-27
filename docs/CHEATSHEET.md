# Terminal cheatsheet

_Open it any time by typing `cheat`._

## Claude Code
- **Status line** (bottom of every session): `  dir │  branch● │ 󰚩 model  effort │ 󰔟 5h % ↻reset · 7d %` (colours come from your Ghostty theme)
  - % colours: green < 50, yellow 50–79, red ≥ 80. `●` = uncommitted changes. `wt:` = you're in a git worktree.
  - Narrow window: drops 7d → countdown → effort text → full dir path.
  - Script: `~/.claude/statusline.sh` · debug: `claude --debug` · test: `echo '{"model":{"display_name":"X"}}' | ~/.claude/statusline.sh`
- `/effort`: change effort mid-session (the status line updates live).

## Ghostty
- `cmd+shift+,`: reload config. Your look lives in `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`.
- Splits: `cmd+shift+k` right · `cmd+shift+o` down · `alt+arrows` move · `cmd+ctrl+arrows` resize · `cmd+shift+enter` zoom · `cmd+shift+e` equalize · `cmd+d` close
- Tabs: `cmd+t` new · `cmd+1..9` jump · `cmd+shift+←/→` prev/next
- ``ctrl+` ``: Quick Terminal, drops down from anywhere (needs Accessibility permission)
- Select text = copied to clipboard. `cmd+shift+r` or `cmd+shift+,` reloads config.
- Font: MesloLGS Nerd Font Mono. Check with `ghostty +list-fonts | grep Meslo`.

## Shell: completion & suggestions
- `TAB`: fuzzy completion menu with previews (fzf-tab). Type to filter, `<` `>` switch groups, `enter` pick.
- Grey suggestion after the cursor (from history): `→` or `ctrl+f` accept all · `alt+f` accept one word.
- `↑/↓`: history entries containing what you've typed (substring search).
- Command colours (fast-syntax-highlighting): green = valid command, red = not found.

## Search
- `ctrl+t`: fuzzy-pick a file under the current dir, inserts its path · `ctrl+r`: fuzzy history · `alt+c`: fuzzy cd into a subdirectory
- `ff [name]`: **find any file on the Mac** (Spotlight, live). `enter` edit/cd · `ctrl+o` open · `ctrl+y` copy path. (Spotlight skips dotfiles/hidden dirs.)
- `fif <text> [dir]`: find text inside files; `enter` opens the editor at that line
- `fcd`: fuzzy cd anywhere under `~`
- `z <part-of-dir>`: jump to a frequently used dir (zoxide learns as you cd) · `zi`: pick interactively
- `**<TAB>`: fzf completion trigger, e.g. `nvim **<TAB>`
- Tools on their own: `rg pattern` (grep), `fd name` (find), `bat file` (cat with colours), `eza -la --icons` (ls), `lazygit`, `delta` (diffs)

## Abbreviations (type, then space: it expands to the full command)
`ctrl+space` = insert a space WITHOUT expanding · `abbr list` = show all · `abbr add x="..."` / `abbr erase x` = manage

| git | | files & editor | | other | |
|---|---|---|---|---|---|
| `g` | git | `..` / `...` | cd up 1 / 2 | `bi` | brew install |
| `gs` `gst` | git status | `ll` | eza -la --icons --git | `bu` | brew update && upgrade |
| `ga` / `gaa` | add / add --all | `lt` | eza tree (2 levels) | `bs` / `bcl` | brew search / cleanup |
| `gc` / `gcm` | commit / commit -m | `cat` | bat --paging=never | `py` | python |
| `gp` / `gpl` | push / pull | `v` | nvim | `fuck` | fix the last command (if installed) |
| `gco` / `gsw` | checkout / switch | `vz` | edit ~/.zshrc | `cc` / `ccr` | claude / claude --resume |
| `gb` / `gd` | branch / diff | `vg` | edit Ghostty config | `cheat` | this file |
| `gl` | log graph | `sz` | exec zsh (reload shell) | `lg` | lazygit |

## Files
- `ls`: icon grid with sizes · `la`: long view with hidden files · `y`: yazi file manager (`q` quits and cds there, `~` shows its keys)
- Settings for this computer only: `~/.zshrc.local`

## Shell keys
- `ctrl+x ctrl+e`: edit the current command in $EDITOR
- `ctrl+a` / `ctrl+e` (or `cmd+←` / `cmd+→`): line start / end
- `ctrl+←/→` or `alt+b` / `alt+f`: word jump (alt+arrows belong to Ghostty split navigation)
- `ctrl+z`: suspend nvim; `ctrl+z` again on an empty prompt brings it back (fg)
- `ctrl+u` (or `cmd+backspace`): clear line · `ctrl+w`: delete word back

## LazyVim survival guide (`v` opens nvim)
1. `<space>` and wait: which-key shows every command. Read the popup; you don't need to memorise.
2. `<space><space>`: find files · `<space>/`: grep text in the project · `<space>,`: switch buffers
3. `<space>e`: file explorer (`a` add, `d` delete, `r` rename, `?` help)
4. `gd` go to definition · `gr` references · `K` hover docs · `<space>ca` code actions · `<space>cr` rename symbol
5. `<space>cf`: format the file (ruff for Python) · `]d` / `[d`: next/prev diagnostic · `<space>xx`: diagnostics list
6. `<space>gg`: lazygit · `]h` / `[h`: next/prev git change
7. `jk` or `Esc`: leave insert mode · `:w` save · `:q` quit · `<space>qq` quit all
8. `gsa` + motion + char: add surround (e.g. `gsaiw"`) · `gsd"`: delete surround · `gsr"'`: replace
9. `<space>cv`: pick a Python venv for the LSP (venv-selector)
10. `<space>l`: Lazy (plugins) · `:LazyExtras`: enable/disable extras · `:Mason`: language servers/tools · `:LazyHealth`: health check

## Git
- `git diff` / `git log -p` / `git show`: rendered by **delta**. `n` / `N` jump between files, `q` quits.
- `git add -p`: stage hunks interactively (also delta-coloured)
- `git pull` rebases your local commits (no merge commits) and auto-stashes uncommitted work
- First `git push` on a new branch sets upstream automatically
- Conflicts show `|||||||` original text between ours/theirs (zdiff3); `rerere` remembers resolutions
- `lg` (lazygit): full TUI. `space` stage, `c` commit, `P` push, `p` pull, `?` help
