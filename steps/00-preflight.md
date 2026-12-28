# 00 Check prerequisites

```sh
uname -m
claude --version
ls -d /opt/homebrew/bin/brew /Applications/Ghostty.app ~/.oh-my-zsh ~/.oh-my-zsh/custom/themes/powerlevel10k
./install.sh --only preflight
```

**Pass:** `uname -m` prints `arm64` and the installer prints no `FAILED`. Missing Ghostty is fine; step 02 installs it. Missing Oh My Zsh or Powerlevel10k is fine; step 03 adds them.

**If it fails**
- Developer tools missing: **USER** runs `xcode-select --install` and finishes the pop-up.
- Homebrew missing from PATH but `/opt/homebrew/bin/brew` exists: the installer handles it. Missing entirely: it needs the Mac password, which you can't type. **USER** opens the Terminal app, runs the command from `README.md` under "Start here", and tells you when it is done. Wait for that; nothing else can go first.
- `x86_64`: stop and tell the user. This setup was only made for Apple Silicon.
- Powerlevel10k was installed another way (for example with brew): fine. Step 03 clones a copy for Oh My Zsh.
