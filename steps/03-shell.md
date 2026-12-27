# 03 Shell and plugins

```sh
./install.sh --only plugins,shell
```

Note the backup stamp. Compare the old and new profile:

```sh
diff ~/.terminal-setup-backup/<stamp>/files/.zshrc ~/.zshrc
```

Append the lines noted in step 01 to `~/.zshrc.local`. Move lines that hold secrets without printing them, then run `chmod 600 ~/.zshrc.local`. Leave out stock Oh My Zsh comments and anything the new `.zshrc` already does.

```sh
zsh -n ~/.zshrc && zsh -n ~/.zshrc.local
zsh -ic 'whence -w ls y ff fif fcd z; print loaded' </dev/null
```

**Pass:** no syntax errors, every name is a function (`z` may be an alias), `loaded` is printed, and every noted line is in `~/.zshrc.local`.

**If it fails**
- `can't change option: zle` or a gitstatus message in this non-terminal check is harmless.
- A plugin file is missing: rerun `./install.sh --only plugins`. For an incomplete plugin folder, move that one folder aside and rerun.
- Powerlevel10k warns about console output: something in `~/.zshrc.local` prints text. Remove the printing.
