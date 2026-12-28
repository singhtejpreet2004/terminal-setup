#!/bin/bash
# Look for secrets and personal data in tracked and new files, and in the full history.
# usage: scripts/scan.sh [file with extra private terms, one per line; keep it OUTSIDE the repo]
cd "$(dirname "$0")/.." || exit 2
git rev-parse --is-inside-work-tree >/dev/null || exit 2
P='/Users/[A-Za-z]|BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20}|github_pat_|sk-[A-Za-z0-9_-]{20}|AKIA[0-9A-Z]{16}|xox[abpr]-|AIza[0-9A-Za-z_-]{30}|(password|passwd|secret|token|api_?key)["'"'"' ]*[:=] *["'"'"']?[A-Za-z0-9/+_-]{12}|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.(com|org|net|io|dev|ai)'
[ -z "${1:-}" ] || [ -s "$1" ] || { echo "terms file missing or empty: $1"; exit 2; }
bad=0
hits=$(git ls-files -co --exclude-standard -z | grep -zv '^scripts/scan.sh$' | xargs -0 grep -nIiE "$P")
[ -z "$hits" ] || { echo "$hits"; bad=1; }
if [ -n "${1:-}" ]; then
  hits=$(git ls-files -co --exclude-standard -z | xargs -0 grep -nIiFf "$1"); [ -z "$hits" ] || { echo "$hits"; bad=1; }
  git rev-parse -q --verify HEAD >/dev/null && { hits=$(git log --all -p --format='%an %ae %cn %ce%n%B' | grep -niFf "$1"); [ -z "$hits" ] || { echo "history:"; echo "$hits"; bad=1; }; }
fi
[ $bad = 0 ] && echo "scan clean" || { echo "scan found possible private data"; exit 1; }
