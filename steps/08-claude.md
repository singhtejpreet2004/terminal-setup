# 08 Claude Code status line

```sh
./install.sh --only claude
jq '{theme, statusLine}' ~/.claude/settings.json
echo '{"model":{"display_name":"Test"},"effort":{"level":"medium"},"rate_limits":{"five_hour":{"used_percentage":12},"seven_day":{"used_percentage":85}},"workspace":{"current_dir":"'"$PWD"'"}}' | ~/.claude/statusline.sh
```

Compare the keys of the backed-up `settings.json`, if there was one, with the new file.

**Pass:** the test prints one coloured line with folder, branch, model, effort, 12% and 85%, and no old setting was lost.

**USER (final report):** restart Claude Code and check the bar at the bottom.

**If it fails**
- The 5h/7d part is missing in real use: the account doesn't report usage, which can happen with API or cloud billing. The rest still works.
- No bar at all: company-managed settings may override `statusLine`. Report it; don't work around it.
- Boxes in place of icons: go back to the font check in step 04.
