# 05 Git

```sh
./install.sh --only git
git config --global --includes core.pager
git config --global --includes user.name
git config --global --includes user.email
```

**USER:** if name or email is empty, ask for the **work** name and email, then set them:

```sh
git config --global user.name "<name>"
git config --global user.email "<email>"
```

Tell the user that `git pull` now rebases instead of merging, unless their own config says otherwise.

**Pass:** the pager is `delta`, and name and email are set.

**If it fails:** if the pager isn't `delta`, the existing `~/.gitconfig` sets its own. That is deliberate; ask before changing it.
