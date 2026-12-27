# ~/.config/zsh/dev-keys.zsh: Editor, history, key bindings.
# Sourced from the end of ~/.zshrc.

# ---- editor: nvim once installed, vim until then
if (( $+commands[nvim] )); then export EDITOR=nvim VISUAL=nvim; else export EDITOR=vim VISUAL=vim; fi

# ---- history (oh-my-zsh already sets share_history, extended_history, ignore_dups/space).
# Not setting inc_append_history: the zsh manual says not to combine it with share_history.
HISTSIZE=100000
SAVEHIST=100000
setopt hist_ignore_all_dups   # a re-run command moves to the end instead of duplicating
setopt hist_reduce_blanks     # trim extra spaces before saving

# ---- keys
# ctrl+z on an empty line: bring the last suspended job (e.g. nvim) back with `fg`
_dev_ctrl_z() {
  if [[ -z $BUFFER ]]; then
    BUFFER=' fg'            # leading space: hist_ignore_space keeps it out of history
    zle accept-line -w
  fi
}
zle -N _dev_ctrl_z
bindkey '^Z' _dev_ctrl_z
# Already bound (no change needed): ctrl+x ctrl+e edit line in $EDITOR · ctrl+←/→ and alt+b/f word jump
# · cmd+←/→ line start/end (Ghostty sends ctrl+a / ctrl+e, so ctrl+e is NOT rebound).
