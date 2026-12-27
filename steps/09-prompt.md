# 09 Prompt audit and additions (Powerlevel10k)

Extra work on top of the base setup. Do it after steps 00 to 08 pass and before the full check (10) and cleanup (11). `~/.p10k.zsh` is the one file you edit by hand.

Part A is the user's request. Part B is what was tested for this repo's config. Where they differ, follow B: it reaches the same result in this prompt style.

## A. The request

Audit and safely update the Powerlevel10k configuration (`~/.p10k.zsh`) and verify the Ghostty + Oh My Zsh setup so that only the missing items are added, with zero regressions or duplicate entries.

### Phase 1: Inspect first (do not edit yet)
1. Check that `~/.p10k.zsh` exists, and inspect:
   - `POWERLEVEL9K_LEFT_PROMPT_ELEMENTS` and `POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS`
   - `my_git_formatter` (how `VCS_STATUS_LOCAL_BRANCH` and `VCS_STATUS_REMOTE_BRANCH` are rendered)
   - `POWERLEVEL9K_VIRTUALENV_SHOW_PYTHON_VERSION`, `POWERLEVEL9K_ANACONDA_CONTENT_EXPANSION`, `POWERLEVEL9K_PYENV_SHOW_SYSTEM` (or equivalent toggles)
   - whether `context`, `status`, `command_execution_time`, `background_jobs`, `rust_version`, `node_version`, `aws`, `gcloud` and `kubecontext` are enabled or commented out
2. Check `~/.zshrc`: Powerlevel10k is sourced cleanly (instant prompt intact if enabled), with no conflicting prompt overrides or slow plugins added.
3. Check the Ghostty config only to confirm the font is a Nerd Font that can render the Apple logo and the Git and Python icons. Don't modify Ghostty settings unless a glyph or font issue is actually present.
4. Print a brief summary table of what is **Already Enabled** and what is **Missing / Needs Update** before making any change.

### Phase 2: Safe backup
If `~/.p10k.zsh` needs changes, first run:

```sh
cp ~/.p10k.zsh ~/.p10k.zsh.bak.$(date +%Y%m%d_%H%M%S)
```

### Phase 3: Apply only the missing changes in `~/.p10k.zsh`
Preserve the existing theme colors, minimal style and prompt layout, including the 2-line prompt if configured. Only add or uncomment what is missing.

1. **Left prompt:** `os_icon` (Apple logo on macOS), `dir`, `vcs` (Git branch and status), `newline` (keep if currently 2-line), `prompt_char`.
2. **Git remote branch:** show the remote branch name (`VCS_STATUS_REMOTE_BRANCH`) alongside the local branch when a tracking branch exists and its name differs from the local one (or clearly indicate tracking status). Do not break `gitstatus` performance or colors.
3. **Right prompt, strictly context-aware.** Every segment stays completely hidden when inactive or irrelevant:
   - `status`: only on a non-zero exit code
   - `command_execution_time`: only if the command took more than 3s
   - `background_jobs`: only if background jobs exist
   - `virtualenv`: only when a Python venv or `uv` `.venv` is activated
   - `anaconda`: only when a Conda environment is active
   - `pyenv`: only when a non-system pyenv version is active in the current project
   - `rust_version`: only inside projects with `Cargo.toml`
   - `node_version`: only inside projects with `package.json`
   - `context`: hidden locally; only shows `user@host` over SSH or as root
   - `aws` / `gcloud` / `kubecontext`: only enable those whose CLI exists on this machine, with `SHOW_ON_COMMAND` so they stay hidden unless typing commands like `aws`, `gcloud`, `kubectl`, `helm` or `terraform`

### Phase 4: Verify and safety check
1. `zsh -n ~/.p10k.zsh` and `zsh -n ~/.zshrc` show zero syntax errors.
2. `~/.p10k.zsh` loads cleanly in a non-destructive subshell, without printing errors or slowing down shell startup.
3. Show a concise diff of the exact changes, and remind the user to run `source ~/.p10k.zsh` or open a new Ghostty tab.

## B. Tested notes for this repo's config

- This `~/.p10k.zsh` uses Powerlevel10k's **Pure** style. It has **no `my_git_formatter`**, and that is fine. Don't add one: it would replace the Pure Git look. Add `git-remotebranch` to `POWERLEVEL9K_VCS_GIT_HOOKS` instead. It shows the remote branch only when its name differs, still through gitstatus.
- Pure blanks every segment icon (`POWERLEVEL9K_VISUAL_IDENTIFIER_EXPANSION=`), so an added `background_jobs` would show nothing and version numbers would be unlabelled. Turn icons back on for those segments only.
- `context` is already hidden locally. Keep it, `time`, the trailing right `newline`, the transient prompt and the instant prompt as they are.
- The Ghostty config is `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`, not `~/.config/ghostty/config`. Its font, `MesloLGS Nerd Font Mono`, has the needed icons. Don't switch it to JetBrainsMono.
- Conda's `base` counts as active. If Conda activates it in every shell, `anaconda` always shows; mention that to the user.

Changes that worked, if the audit finds them missing:
- Left: `os_icon` before `dir`.
- Right, in this order: `status`, `command_execution_time`, `background_jobs`, `virtualenv`, `anaconda`, `pyenv`, `rust_version`, `node_version`, then those of `aws`, `gcloud`, `kubecontext` whose CLI exists, then the existing `context`, `time`, `newline`.
- Change `POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD` from 5 to 3, in place.
- Add `git-remotebranch` to the existing `POWERLEVEL9K_VCS_GIT_HOOKS` list.
- Add once, just above the `POWERLEVEL9K_TRANSIENT_PROMPT` line (leave out cloud lines you didn't enable):

```zsh
  typeset -g POWERLEVEL9K_MODE=nerdfont-v3
  typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND=$white
  typeset -g POWERLEVEL9K_STATUS_OK=false
  typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND=$red
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_VERBOSE=false
  typeset -g POWERLEVEL9K_PYENV_PROMPT_ALWAYS_SHOW=false
  typeset -g POWERLEVEL9K_PYENV_SHOW_SYSTEM=false
  typeset -g POWERLEVEL9K_{RUST,NODE}_VERSION_PROJECT_ONLY=true
  typeset -g POWERLEVEL9K_{ANACONDA,PYENV,RUST_VERSION,NODE_VERSION,AWS,GCLOUD,KUBECONTEXT,BACKGROUND_JOBS}_FOREGROUND=$grey
  typeset -g POWERLEVEL9K_{BACKGROUND_JOBS,STATUS_ERROR,RUST_VERSION,NODE_VERSION}_VISUAL_IDENTIFIER_EXPANSION='${P9K_VISUAL_IDENTIFIER}'
  typeset -g POWERLEVEL9K_AWS_SHOW_ON_COMMAND='aws|terraform'
  typeset -g POWERLEVEL9K_GCLOUD_SHOW_ON_COMMAND='gcloud|gsutil|terraform'
  typeset -g POWERLEVEL9K_KUBECONTEXT_SHOW_ON_COMMAND='kubectl|helm|k9s|terraform'
```

## Pass check

Measure startup before and after the edit with the first command:

```sh
hyperfine -N --warmup 2 -r 5 "zsh -i -c exit"
zsh -n ~/.p10k.zsh && zsh -n ~/.zshrc
zsh -ic 'print -l $POWERLEVEL9K_LEFT_PROMPT_ELEMENTS -- $POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS; print loaded' </dev/null
diff "$(ls -t ~/.p10k.zsh.bak.* | head -1)" ~/.p10k.zsh
```

**Pass:** no syntax errors, `loaded` is printed, no element appears twice (`newline` may be in both prompts), startup isn't noticeably slower, and the diff contains only the changes above.

**USER (final report):** in a new Ghostty tab, look for the Apple logo; run `false` and `sleep 4`; and open a folder with a `package.json`.

**If it fails:** copy the `.bak` file back, check that the prompt loads again, then reapply the changes one at a time.

From here on, don't rerun the installer's `shell` stage: it would put the repo's `~/.p10k.zsh` back. If you must, repeat this step afterwards.
