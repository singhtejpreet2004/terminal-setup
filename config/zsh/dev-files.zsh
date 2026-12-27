# ~/.config/zsh/dev-files.zsh: file listing + file manager. Sourced from ~/.zshrc.
#
#   ls          grid with icons; under each name, in faded italics: file size, or folder size + item count
#   ll / l      long view (eza): icons, git status, human sizes, directories first
#   la          long view including hidden files
#   lt [depth]  tree view (default depth 2), honours .gitignore
#   y           yazi; quitting with q cds the shell to the directory you were in
#
# `ls` understands the usual flags (-a -A -l -t -S -r -R -d -1 -h -G). Anything it
# doesn't recognise goes to the real /bin/ls, and so does output that isn't
# going to a terminal (`ls | grep`, `$(ls)`), so scripts see plain ls behaviour.
# `command ls` always runs the system ls.
#
# Tweak the look with:
#   LSG_META_STYLE  SGR codes for the size line   (default: italic + Tokyo Night grey)
#   LSG_GAP         spaces between columns         (default: 3)

zmodload -F zsh/stat b:zstat 2>/dev/null

# ---- colours: Tokyo Night LS_COLORS via vivid (cached; regenerated when vivid changes)
if (( $+commands[vivid] )); then
  () {
    local cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/ls-colors-tokyonight bin=${commands[vivid]:A} first
    [[ -r $cache ]] && read -r first < $cache
    if [[ $first != "# $bin" ]]; then
      mkdir -p ${cache:h} 2>/dev/null
      if ! { print -r -- "# $bin"; vivid generate tokyonight-night } >| $cache 2>/dev/null; then
        export LS_COLORS=$(vivid generate tokyonight-night); return   # cache not writable
      fi
    fi
    export LS_COLORS=${"$(<$cache)"#*$'\n'}
  }
fi
export EZA_ICONS_AUTO=1          # plain `eza` gets icons whenever it prints to a terminal
export EZA_ICON_SPACING=1
: ${LSG_META_STYLE:='3;38;2;115;122;162'}
: ${LSG_GAP:=3}

unalias ls l ll la lsa lt tree 2>/dev/null

typeset -ga _lsg_eza_base=(--icons=always --group-directories-first --no-quotes)

# ---- human-readable size → $REPLY  (512 B · 4.2 KB · 128 MB · 1.3 GB)
_lsg_hsize() {
  local -F v=$1; local -a u=(B KB MB GB TB PB); local i=1
  while (( v >= 1024 && i < $#u )); do (( v /= 1024.0, i++ )); done
  if (( i == 1 ));      then REPLY="${1} B"
  elif (( v >= 100 ));  then printf -v REPLY '%.0f %s' v $u[i]
  else printf -v REPLY '%.1f %s' v $u[i]; REPLY=${REPLY/.0 / }
  fi
}

# ---- text under one entry → $REPLY
_lsg_meta() {
  local p=$1 hidden=$2
  if [[ -L $p ]]; then   # eza already prints "name -> target"; describe what it points at
    if [[ ! -e $p ]]; then REPLY="broken link"; return; fi
    _lsg_meta ${p:A} $hidden; REPLY="↪ $REPLY"
  elif [[ -d $p ]]; then
    if [[ ! -r $p || ! -x $p ]]; then REPLY="no access"; return; fi
    local -a kids; local cnt sz=${_lsg_dsz[${p:A}]}
    if (( hidden )); then kids=($p/*(DN)); else kids=($p/*(N)); fi
    case $#kids in 0) cnt="empty" ;; 1) cnt="1 item" ;; *) cnt="$#kids items" ;; esac
    if [[ -n $sz ]]; then
      _lsg_hsize $(( sz * 1024 )); REPLY="$REPLY · $cnt"
    elif (( _lsg_dsz_on )) && [[ $cnt != empty ]]; then
      REPLY="$cnt · …"                                   # size still being computed
    else
      REPLY=$cnt
    fi
  else
    local -a s; zstat -A s +size -- $p 2>/dev/null || { REPLY="?"; return; }
    _lsg_hsize $s[1]
  fi
}

# ---- folder sizes: _lsg_dirsizes <dir...> fills $_lsg_dsz[abs path]=KB
# Cached results are used while fresh (LSG_DU_TTL s, default 600, and the folder
# itself unchanged). The rest are computed with up to 8 parallel `du`; ls waits at most
# LSG_DU_BUDGET s (default 0.8) and the remainder finish in the background for next time.
typeset -gA _lsg_dsz; typeset -gi _lsg_dsz_on=0
_lsg_dirsizes() {
  _lsg_dsz=(); _lsg_dsz_on=0
  [[ ${LSG_DIR_SIZES:-1} == 1 ]] || return
  (( $# <= ${LSG_DU_MAX:-300} )) || return               # huge folders: skip sizes
  zmodload zsh/datetime zsh/zselect 2>/dev/null
  _lsg_dsz_on=1
  local cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/lsg-dirsizes now=$EPOCHSECONDS ttl=${LSG_DU_TTL:-600}
  local -A want cached; local d line e kb dp
  for d in "$@"; do want[$d]=1; done
  if [[ -r $cache ]]; then
    for line in "${(@f)$(<$cache)}"; do
      e=${line%%$'\t'*}; line=${line#*$'\t'}; kb=${line%%$'\t'*}; dp=${line#*$'\t'}
      (( $+want[$dp] )) && cached[$dp]="$e $kb"
    done
  fi
  local -a todo m
  for d in "$@"; do
    if [[ -n $cached[$d] ]]; then
      e=${cached[$d]% *}
      zstat -A m +mtime -- $d 2>/dev/null
      if (( now - e < ttl && m[1] <= e )); then _lsg_dsz[$d]=${cached[$d]#* }; continue; fi
    fi
    [[ -r $d && -x $d ]] && todo+=$d
  done
  (( $#todo )) || return

  local out=$(mktemp -t lsg-du.XXXXXX)
  {
    print -rN -- $todo | xargs -0 -P 8 -n 1 du -skA -- 2>/dev/null >> $out
    mkdir -p ${cache:h} 2>/dev/null
    local l s=$EPOCHSECONDS
    for l in "${(@f)$(<$out)}"; do [[ -n $l ]] && print -r -- "$s"$'\t'"$l"; done >> $cache 2>/dev/null
    (( $(wc -l < $cache 2>/dev/null) > 5000 )) && { tail -n 2000 $cache > $cache.$$ && mv -f $cache.$$ $cache } 2>/dev/null
    rm -f $out
  } &!
  local -F t0=$EPOCHREALTIME budget=${LSG_DU_BUDGET:-0.8}; local -a got
  while :; do
    [[ -r $out ]] && got=("${(@f)$(<$out)}") || got=()
    (( ${#${got:#}} >= $#todo || EPOCHREALTIME - t0 > budget )) && break
    zselect -t 2
  done
  for line in ${got:#}; do _lsg_dsz[${line#*$'\t'}]=${line%%$'\t'*}; done
}

# ---- cut a styled string to <max> visible columns, keeping escape codes intact → $REPLY
_lsg_trunc() {
  setopt localoptions extendedglob
  local s=$1 out="" seq ch; local -i max=$2 w=0
  while [[ -n $s ]]; do
    if [[ $s == $'\e]'* ]]; then                         # OSC (hyperlink) … ESC \
      seq=${s%%$'\e\\'*}; out+=$seq$'\e\\'; s=${s#*$'\e\\'}; continue
    elif [[ $s == $'\e['* ]]; then                       # CSI (colour)
      seq=${(M)s##$'\e['[0-9;:]#[a-zA-Z]}; out+=$seq; s=${s#$seq}; continue
    fi
    ch=${s[1]}; (( w + ${(m)#ch} > max - 1 )) && break
    out+=$ch; (( w += ${(m)#ch} )); s=${s[2,-1]}
  done
  REPLY="$out…"$'\e[0m\e]8;;\e\\'
}

# ---- grid renderer: _lsg_grid <hidden 0|1> <eza flags...> -- <eza targets...>
# Two eza passes in identical order: one styled (colour + icon + hyperlink), one plain
# (for paths and display widths). Laid out column-major like ls.
_lsg_grid() {
  local hidden=$1; shift
  local -a flags targets; local i
  i=${@[(i)--]}; flags=("${@[1,i-1]}"); targets=("${@[i+1,-1]}")

  local -a styled plain
  styled=("${(@f)$(eza -1 --color=always --hyperlink=always $_lsg_eza_base $flags -- $targets 2>/dev/null)}")
  plain=("${(@f)$(eza -1 --color=never --icons=never --no-quotes --group-directories-first $flags -- $targets 2>/dev/null)}")
  [[ -z ${plain[*]} ]] && return 0
  if (( $#styled != $#plain )); then  # odd filenames (e.g. newlines): eza's own grid is safer
    eza --color=always $_lsg_eza_base $flags -- $targets; return
  fi

  # listing one directory: eza prints bare names, so prefix them with the directory
  local base=""
  if (( $#targets == 1 && ! ${flags[(I)-d]} )) && [[ -d $targets[1] && $targets[1] != . ]]; then
    base=${targets[1]%/}/
  fi
  local cols=${COLUMNS:-80} gap=$LSG_GAP
  # one very long name shouldn't collapse the grid to a single column: cap the cell width
  local cap=${LSG_MAX_WIDTH:-$(( cols / 3 > 32 ? cols / 3 : 32 ))}
  (( cap > cols )) && cap=$cols

  local -a meta nw mw cw paths dirs; local n=$#plain w=0 p
  for (( i = 1; i <= n; i++ )); do
    p=$plain[i]; [[ -n $base && $p != /* ]] && p=$base$p
    [[ $p == *' -> '* && -L ${p%% -> *} ]] && p=${p%% -> *}    # symlink shown with its target
    paths[i]=$p; [[ -d $p ]] && dirs+=${p:A}
  done
  _lsg_dirsizes ${(u)dirs}
  for (( i = 1; i <= n; i++ )); do
    _lsg_meta $paths[i] $hidden
    meta[i]=$REPLY; nw[i]=$(( 2 + ${(m)#plain[i]} )); mw[i]=$(( 2 + ${(m)#REPLY} ))
    cw[i]=$(( nw[i] > mw[i] ? nw[i] : mw[i] ))
  done
  # big directories: size columns for 95% of entries and truncate the few outliers
  if (( n >= 20 )); then
    local -a sorted=(${(on)cw}); local p95=$sorted[$(( (n * 95 + 99) / 100 ))]
    (( p95 < cap )) && cap=$p95
  fi
  for (( i = 1; i <= n; i++ )); do
    if (( nw[i] > cap )); then _lsg_trunc $styled[i] $cap; styled[i]=$REPLY; nw[i]=$cap; fi
    if (( mw[i] > cap )); then meta[i]="${meta[i][1,cap-3]}…"; mw[i]=$cap; fi
    (( nw[i] > w )) && w=$nw[i]; (( mw[i] > w )) && w=$mw[i]
  done

  local cell=$(( w + gap )) ncol=$(( (cols + gap) / (w + gap) ))
  (( ncol < 1 )) && ncol=1; (( ncol > n )) && ncol=n
  local nrow=$(( (n + ncol - 1) / ncol )); ncol=$(( (n + nrow - 1) / nrow ))

  local r c k l1 l2 ms=$'\e['"${LSG_META_STYLE}m" mr=$'\e[0m'
  for (( r = 1; r <= nrow; r++ )); do
    l1="" l2=""
    for (( c = 0; c < ncol; c++ )); do
      k=$(( c * nrow + r )); (( k > n )) && break
      if (( c + 1 < ncol && k + nrow <= n )); then
        l1+="$styled[k]${(l:cell-nw[k]:: :)}"
        l2+="  $ms$meta[k]$mr${(l:cell-mw[k]:: :)}"
      else
        l1+="$styled[k]"; l2+="  $ms$meta[k]$mr"
      fi
    done
    print -r -- "$l1"; print -r -- "$l2"
  done
}

# ---- ls
ls() {
  (( $+commands[eza] )) || { command ls -G "$@"; return }   # eza missing: plain ls
  [[ -t 1 ]] || { command ls "$@"; return }

  local -a paths efl; local a o
  local long=0 hidden=0 one=0 rev=0 sort="" recurse=0 dirself=0 endopts=0
  for a in "$@"; do
    if (( endopts )) || [[ $a != -?* ]]; then paths+=$a; continue; fi
    [[ $a == -- ]] && { endopts=1; continue }
    [[ $a == --* ]] && { eza $_lsg_eza_base --git "$@"; return }   # long options → eza as-is
    for o in ${(s::)a#-}; do
      case $o in
        l) long=1 ;;           a|A) hidden=1 ;;      1) one=1 ;;
        t) sort=age ;;         S) sort=size ;;       r) rev=1 ;;
        R) recurse=1 ;;        d) dirself=1 ;;       h|G|F|p) ;;
        *) command ls -G "$@"; return ;;              # unknown flag → real ls
      esac
    done
  done
  (( $#paths )) || paths=(.)

  (( hidden )) && efl+=(-a)
  (( dirself )) && efl+=(-d)
  case $sort in
    age)  efl+=(-s age) ;;                                   # newest first, like ls -t
    size) efl+=(-s size); (( rev = !rev )) ;;                # biggest first, like ls -S
  esac
  (( rev )) && efl+=(-r)

  if (( long )); then
    (( recurse )) && efl+=(-R)
    eza -l --git --smart-group --time-style='+%d %b %H:%M' $_lsg_eza_base $efl -- $paths
    return
  fi
  if (( one || recurse )); then
    (( recurse )) && efl+=(-R); (( one )) && efl+=(-1)
    eza $_lsg_eza_base $efl -- $paths
    return
  fi

  # grid: files given on the command line first, then each directory (with a header if >1 target)
  local -a files dirs
  for a in $paths; do
    if [[ -d $a ]] && (( ! dirself )); then dirs+=$a
    elif [[ -e $a || -L $a ]]; then files+=$a
    else print -u2 "ls: $a: No such file or directory"
    fi
  done
  (( $#files )) && _lsg_grid $hidden $efl -d -- $files
  local first=1
  for a in $dirs; do
    if (( $#paths > 1 )); then
      (( first && ! $#files )) || print
      print -P "%B${a//\%/%%}:%b"
    fi
    _lsg_grid $hidden $efl -- $a
    first=0
  done
}

# ---- long + tree views
ll() { eza -l --git --smart-group --header --time-style='+%d %b %H:%M' $_lsg_eza_base "$@" }
l()  { ll "$@" }
la() { ll -a "$@" }
lt() {
  local depth=2
  [[ $1 == <-> ]] && { depth=$1; shift }
  eza --tree --level=$depth --git-ignore $_lsg_eza_base "${@:-.}"
}
(( $+commands[tree] )) || tree() { eza --tree $_lsg_eza_base "${@:-.}" }

# ---- yazi: `y` opens it; quitting with q leaves the shell in the last directory (Q doesn't)
y() {
  local tmp=$(mktemp -t yazi-cwd.XXXXXX) cwd
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [[ -n $cwd && $cwd != $PWD ]] && builtin cd -- "$cwd"
  command rm -f -- "$tmp"
}
