#!/bin/zsh -f
# ~/.claude/statusline.sh: Claude Code status line ().
# Input: session JSON on stdin (https://code.claude.com/docs/en/statusline).
# Output: one line. dir │ git branch │ model+effort │ 5h/7d usage
# Always exits 0 (a non-zero exit blanks the line).
# Also writes a summary to ~/.cache/claude-statusline/last.txt (for a future SwiftBar plugin).

export LC_ALL=en_US.UTF-8
setopt extended_glob
zmodload zsh/datetime                       # $EPOCHSECONDS, no `date` fork
zmodload -F zsh/files b:zf_mv b:zf_mkdir    # builtin mv/mkdir, no fork

# Nerd Font icons as UTF-8 byte escapes (locale-independent).
I_MODEL=$'\xf3\xb0\x9a\xa9'   # U+F06A9 nf-md-robot
I_EFFORT=$'\xef\x83\xa7'      # U+F0E7  nf-fa-bolt
I_USAGE=$'\xf3\xb0\x94\x9f'   # U+F051F nf-md-timer_sand
I_BRANCH=$'\xee\x9c\xa5'      # U+E725  nf-dev-git_branch
I_DIR=$'\xef\x81\xbc'         # U+F07C  nf-fa-folder_open

# ANSI-16 only: Ghostty maps these to the active theme (TokyoNight: blue #7aa2f7,
# magenta #bb9af7, cyan #7dcfff, yellow #e0af68, green #9ece6a, red #f7768e).
E=$'\e'; R="${E}[0m"; DIM="${E}[2m"; BOLD="${E}[1m"
RED="${E}[31m"; GRN="${E}[32m"; YEL="${E}[33m"; BLU="${E}[34m"; MAG="${E}[35m"; CYN="${E}[36m"
SEP=" $DIM│$R "; DOT=" $DIM·$R "

{  # whole body: the `always` block guarantees exit 0 even after a fatal error
# ---- one jq call for every field (fields joined by \x1f so empty ones survive)
IFS= read -rd '' input
out=$(jq -r 'def s: if . == null then "" else tostring end;
             def p: if . == null then "" else (round|tostring) end;
  [ (.model.display_name|s), (.effort.level|s),
    (.rate_limits.five_hour.used_percentage|p), (.rate_limits.five_hour.resets_at|s),
    (.rate_limits.seven_day.used_percentage|p),
    ((.workspace.current_dir // .cwd)|s), (.workspace.git_worktree|s), (.session_id|s)
  ] | join("\u001f")' <<<"$input" 2>/dev/null)
f=("${(@ps:\x1f:)out}")
model=${f[1]:-Claude} effort=$f[2] p5=$f[3] r5=$f[4] p7=$f[5] dir=$f[6] wt=$f[7] sid=${f[8]:-nosession}
now=$EPOCHSECONDS

pct() {  # colour a percentage by threshold, ANSI-16 only (sets REPLY, no fork)
  local c=$GRN; (( $1 >= 50 )) && c=$YEL; (( $1 >= 80 )) && c=$RED
  REPLY="$c$1%$R"
}
P5C=""; P7C=""
[[ -n $p5 ]] && pct $p5 && P5C=$REPLY
[[ -n $p7 ]] && pct $p7 && P7C=$REPLY

# ---- git branch (cached per session for 5 s; one git call: status v2 --branch)
branch=""
if [[ -n $dir && -d $dir ]]; then
  cache="${TMPDIR:-/tmp}/cc-sl-$sid"
  if [[ -r $cache ]]; then
    c=("${(@f)$(<$cache)}")
    [[ $c[1] == "$dir" ]] && (( now - c[2] < 5 )) && branch=$c[3] && hit=1
  fi
  if [[ -z $hit ]]; then
    st=$(GIT_OPTIONAL_LOCKS=0 git -C "$dir" status --porcelain=v2 --branch -uno 2>/dev/null)
    if [[ -n $st ]]; then
      local_lines=("${(@f)st}")
      for l in $local_lines; do
        case $l in
          '# branch.oid '*)  oid=${l#\# branch.oid } ;;
          '# branch.head '*) head=${l#\# branch.head } ;;
          '#'*) ;;
          *) dirty="●"; break ;;
        esac
      done
      [[ $head == '(detached)' ]] && head=${oid[1,7]}
      branch="$head$dirty"
    fi
    print -r -- "$dir"$'\n'"$now"$'\n'"$branch" > "$cache.$$" && zf_mv -f "$cache.$$" "$cache"
  fi
fi

# ---- directory: ~-abbreviated, parent components shortened to 1 char (2 for dotdirs)
d=${dir/#$HOME/\~}
parts=("${(@s:/:)d}"); short=""
for (( i = 1; i < $#parts; i++ )); do
  x=$parts[i]; [[ $x == .* ]] && x=${x[1,2]} || x=${x[1]}
  short+="$x/"
done
short+=$parts[-1]; [[ $d == /* && $short != /* ]] && short="/$short"
base=${dir:t}; [[ $d == '~' ]] && base='~'

# ---- reset countdown
reset=""
if [[ -n $r5 ]] && (( r5 > now )); then
  s=$(( r5 - now )); h=$(( s / 3600 )); m=$(( s % 3600 / 60 ))
  (( h > 0 )) && reset="↻${h}h${m}m" || reset="↻${m}m"
fi

# ---- render at a given drop level (sets $line, no fork):
# 0 full · 1 −7d · 2 −countdown · 3 effort icon only · 4 dir basename
# Order: dir (blue) │ branch (magenta, dirty ● yellow) │ model (cyan) + effort (yellow) │ usage
render() {
  local lvl=$1 seg u; line=""
  if [[ -n $dir ]]; then
    (( lvl >= 4 )) && seg=$base || seg=$short
    line="$BLU$I_DIR $BOLD$seg$R"
  fi
  if [[ -n $branch ]]; then
    seg="$MAG$I_BRANCH ${branch%●}$R"; [[ $branch == *● ]] && seg+="$YEL●$R"
    [[ -n $wt ]] && seg+=" ${DIM}wt:$wt$R"
    line+="${line:+$SEP}$seg"
  fi
  seg="$CYN$I_MODEL $model$R"
  if [[ -n $effort ]]; then (( lvl >= 3 )) && seg+=" $YEL$I_EFFORT$R" || seg+="  $YEL$I_EFFORT $effort$R"; fi
  line+="${line:+$SEP}$seg"
  if [[ -n $p5 || -n $p7 ]]; then
    u=""
    [[ -n $p5 ]] && u+=" ${DIM}5h$R $P5C" && [[ -n $reset ]] && (( lvl < 2 )) && u+=" $DIM$reset$R"
    [[ -n $p7 ]] && (( lvl < 1 )) && { [[ -n $p5 ]] && u+="$DOT" || u+=" "; u+="${DIM}7d$R $P7C"; }
    [[ -n $u ]] && line+="$SEP$GRN$I_USAGE$R$u"
  fi
  return 0
}

budget=$(( ${COLUMNS:-0} > 0 ? COLUMNS - 4 : 10000 ))
for lvl in 0 1 2 3 4; do
  render $lvl; plain=${line//$E\[[0-9;]#m/}
  (( $#plain <= budget )) && break
done
print -r -- "$line"

# ---- summary for SwiftBar (builtins only; atomic replace)
cd_=${XDG_CACHE_HOME:-$HOME/.cache}/claude-statusline
[[ -d $cd_ ]] || zf_mkdir -p $cd_ 2>/dev/null
[[ -w $cd_ ]] && { print -r -- "$plain"
  print -r -- "model=$model"; print -r -- "effort=$effort"
  print -r -- "five_hour_pct=$p5"; print -r -- "five_hour_resets_at=$r5"
  print -r -- "seven_day_pct=$p7"; print -r -- "dir=$dir"; print -r -- "branch=$branch"
  print -r -- "updated=$now"
} 2>/dev/null > "$cd_/last.txt.$$" && zf_mv -f "$cd_/last.txt.$$" "$cd_/last.txt" 2>/dev/null
} always { exit 0 }
