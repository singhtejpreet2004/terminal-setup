# 05 Git

```sh
./install.sh --only git
git config --global --includes core.pager
git config --global --includes user.name
git config --global --includes user.email
```

**USER (final report):** if name or email is empty, don't guess and don't wait. Give the user these commands for their **work** identity:

```sh
git config --global user.name "<name>"
git config --global user.email "<email>"
```

Tell the user that `git pull` now rebases instead of merging, unless their own config says otherwise.

**Pass:** the pager is `delta`, and name and email are set or listed for the user.

**If it fails:** if the pager isn't `delta`, the existing `~/.gitconfig` sets its own. That is deliberate; ask before changing it.
