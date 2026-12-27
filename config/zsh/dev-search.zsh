# ~/.config/zsh/dev-search.zsh: search helpers (plain functions, no startup cost).

_dev_edit() { if (( $+commands[${EDITOR:-nvim}] )); then ${EDITOR:-nvim} "$@"; else open "${@[-1]}"; fi }

# ff [query]: find any file on the Mac through Spotlight's index, live as you type.
#   enter → open in $EDITOR (dirs: cd) · ctrl+o → `open` (Finder/default app) · ctrl+y → copy path
ff() {
  local sel
  sel=$(fzf --disabled --query "$*" \
      --prompt 'spotlight> ' --header 'enter: edit/cd · ctrl+o: open · ctrl+y: copy path' \
      --bind 'start:reload:[ -n {q} ] && mdfind -name {q} 2>/dev/null | head -3000 || true' \
      --bind 'change:reload:sleep 0.1; [ -n {q} ] && mdfind -name {q} 2>/dev/null | head -3000 || true' \
      --bind 'ctrl-o:execute-silent(open {})' \
      --bind 'ctrl-y:execute-silent(printf %s {} | pbcopy)+abort' \
      --preview '[ -d {} ] && eza --tree --level=1 --icons=always --color=always {} || bat --color=always --style=numbers --line-range=:200 {}') || return
  [[ -d $sel ]] && cd "$sel" || _dev_edit "$sel"
}

# fif <pattern> [dir]: find text inside files (ripgrep), preview at the match, enter opens $EDITOR at that line
fif() {
  [[ -z $1 ]] && { print -u2 'usage: fif <pattern> [dir]'; return 1; }
  local sel
  sel=$(rg --color=always --line-number --no-heading --smart-case --hidden --glob '!.git' -- "$1" "${2:-.}" |
    fzf --ansi --delimiter : \
        --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' \
        --preview-window '+{2}-/2') || return
  _dev_edit +${${sel#*:}%%:*} "${sel%%:*}"
}

# fcd: fuzzy cd into any directory under ~ (skips ~/Library and build/env junk)
fcd() {
  local d
  d=$(fd --type d --hidden --follow --exclude .git --exclude node_modules --exclude .venv \
        --exclude __pycache__ --exclude Library --exclude .Trash \
        --exclude miniconda3 --exclude .conda --exclude site-packages --exclude .cache --exclude .npm . ~ |
      fzf --preview 'eza --tree --level=2 --icons=always --color=always {} | head -100') && cd "$d"
}
