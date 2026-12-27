# 00 Check prerequisites

```sh
uname -m
claude --version
ls -d /Applications/Ghostty.app ~/.oh-my-zsh ~/.oh-my-zsh/custom/themes/powerlevel10k
./install.sh --only preflight
```

**Pass:** `uname -m` prints `arm64` and the installer prints no `FAILED`. Missing Oh My Zsh or Powerlevel10k is fine; step 03 adds them.

**If it fails**
- Developer tools missing: **USER** runs `xcode-select --install` and finishes the pop-up.
- Homebrew missing from PATH but `/opt/homebrew/bin/brew` exists: the installer handles it. Missing entirely: **USER** installs it from https://brew.sh.
- `x86_64`: stop and tell the user. This setup was only made for Apple Silicon.
- Powerlevel10k was installed another way (for example with brew): fine. Step 03 clones a copy for Oh My Zsh.
