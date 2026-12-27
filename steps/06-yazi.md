# 06 Yazi

```sh
./install.sh --only yazi
ya pkg list
```

**Pass:** 10 plugins and the `tokyo-night` flavor are listed.

**USER (final report):** in a new Ghostty window, type `y`, move onto an image and check the preview. `q` quits.

**If it fails**
- A hash or download error: check the network, then rerun. Don't delete the hashes in `package.toml`.
- `y` shows an `init.lua` error: a plugin is missing. Rerun the stage.
