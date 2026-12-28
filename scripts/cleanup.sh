#!/bin/bash
# Last step: check the setup once more, then delete this downloaded repo and the setup's temporary files.
#   scripts/cleanup.sh         show what would be deleted
#   scripts/cleanup.sh --yes   delete it
# Kept: the installed settings and ~/.terminal-setup-backup (your old files, plus a copy of the undo command).
main() {
  local repo bk="$HOME/.terminal-setup-backup" f extra credits
  repo=$(cd "$(dirname "$0")/.." && pwd -P) || exit 1
  stop() { echo "NOT DELETED: $*" >&2; exit 1; }
  [ -f "$repo/install.sh" ] && [ -f "$repo/versions.lock" ] && [ -d "$repo/.git" ] || stop "$repo is not a terminal-setup clone"
  [ "$repo" != "$(cd "$HOME" && pwd -P)" ] || stop "the repo is the home folder"
  case $(git -C "$repo" remote get-url origin 2>/dev/null) in *singhtejpreet2004/terminal-setup*) ;; *) stop "unexpected origin remote" ;; esac
  # Claude Code's own .claude folders and Finder's .DS_Store files don't count as your work.
  extra=$(git -C "$repo" status --porcelain --ignored) || stop "git status failed"
  extra=$(printf '%s\n' "$extra" | grep -vE '^(\?\?|!!) (.*/)?(\.claude/.*|\.DS_Store)$')
  [ -z "$extra" ] || { echo "$extra"; stop "the clone has files or changes that are not in the repo"; }
  [ -z "$(git -C "$repo" log --branches --not --remotes --oneline)" ] && [ -z "$(git -C "$repo" stash list)" ] || stop "the clone has commits or stashes that were never pushed"
  "$repo/verify.sh" > "${TMPDIR:-/tmp}/ts-verify.log" 2>&1 || { grep FAIL "${TMPDIR:-/tmp}/ts-verify.log"; stop "verify.sh does not pass yet"; }
  if [ "${1:-}" != --yes ]; then
    echo "All checks pass. Would delete: $repo and the setup logs (ts-*.log). Run again with --yes."; exit 0
  fi
  if [ -d "$bk" ]; then
    cp "$repo/install.sh" "$bk/undo.sh" && chmod 755 "$bk/undo.sh" || stop "could not save the undo command"
    echo "Undo: $bk/undo.sh --list-backups, then $bk/undo.sh --restore <stamp>"
  fi
  for f in nvim mason verify; do rm -f "${TMPDIR:-/tmp}/ts-$f.log"; done
  credits=$(cat "$repo/scripts/credits.txt")
  cd "$HOME" && rm -rf "$repo" && [ ! -e "$repo" ] || stop "could not remove $repo completely"
  echo "Deleted $repo"; echo "$credits"
}
main "$@"; exit
