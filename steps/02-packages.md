# 02 Packages and fonts

```sh
./install.sh --only packages
brew bundle check --file=Brewfile --no-upgrade
```

This downloads a lot. Run it in the background or with a long timeout.

**Pass:** `The Brewfile's dependencies are satisfied.`

**If it fails**
- One package fails: run `brew install <name>` alone and read its error.
- A font cask says the file already exists: the font was installed by hand. **USER** decides whether to replace it with `brew install --cask --force <cask>`.
- Blocked by company policy: stop and report which package.
