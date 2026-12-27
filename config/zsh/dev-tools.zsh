# ~/.config/zsh/dev-tools.zsh: Sourced at the end of ~/.zshrc.
# fzf / zoxide init, fzf-tab previews, autosuggestion keys. Startup-cheap:
# tool init scripts are cached and regenerated only when the tool is upgraded.

# ---- cached init: run "<cmd>" once, reuse the output until the binary changes
_dev_cached_init() {  # usage: _dev_cached_init <name> <binary> <cmd...>
  local name=$1 bin=${commands[$2]:A} cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/init-$1.zsh first
  [[ -n $bin ]] || return 0
  [[ -r $cache ]] && read -r first < $cache
  if [[ $first != "# $bin" ]]; then
    shift 2; mkdir -p ${cache:h}
    { print -r -- "# $bin"; "$@" } >| $cache
  fi
  source $cache
}

# ---- fzf: ctrl+t files · ctrl+r history · alt+c cd into a directory
_dev_fd_excl=(--exclude .git --exclude node_modules --exclude .venv --exclude __pycache__)
export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow ${_dev_fd_excl[*]}"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type d --hidden --follow ${_dev_fd_excl[*]}"
export FZF_DEFAULT_OPTS='--height=60% --layout=reverse --border'
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons=always --color=always {} | head -200'"
_dev_cached_init fzf fzf fzf --zsh

# ---- zoxide: `z foo` jumps to the best-matching dir you've visited · `zi` picks with fzf
_dev_cached_init zoxide zoxide zoxide init zsh

# ---- fzf-tab: TAB opens fuzzy completion with previews (replaces the zsh menu)
zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:*:*' fzf-preview \
  '[[ -d $realpath ]] && eza -1 --icons=always --color=always $realpath || { [[ -f $realpath ]] && bat --color=always --style=numbers --line-range=:200 $realpath }'

# ---- zsh-autosuggestions: → or ctrl+f accept all · alt+f accept one word
bindkey '^F' autosuggest-accept

# ---- thefuck (optional): after a mistyped command, type `fuck` to fix it
_dev_cached_init thefuck thefuck thefuck --alias
