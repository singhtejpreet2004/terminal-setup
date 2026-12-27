# 04 Ghostty

```sh
./install.sh --only ghostty
/Applications/Ghostty.app/Contents/MacOS/ghostty +show-config | grep -E '^(theme|font-family|font-size)'
/Applications/Ghostty.app/Contents/MacOS/ghostty +list-fonts | grep 'MesloLGS Nerd Font Mono'
```

**Pass:** theme is TokyoNight, the font is MesloLGS Nerd Font Mono at size 16, and the font is listed.

**USER (final report):** quit Ghostty fully (Cmd+Q) and open it again. This ends a Claude session running inside it, so it must wait until everything is done. Confirm that `ls` shows icons, not boxes. For the drop-down terminal (Ctrl+`), allow Ghostty in System Settings > Privacy & Security > Accessibility. If company policy blocks that, only the drop-down shortcut is lost.

**If it fails**
- Config rejected: Ghostty is probably old. This config was made with 1.4.0. **USER** updates it.
- Font not listed: open the `MesloLGSNerdFontMono-*.ttf` files from `~/Library/Fonts` in Font Book, or log out and in.
