# Proposal

## Why

Opening a new tab feels slow, but the README's check (`zsh -i -c exit`) reports about 70ms, well under the 100ms budget. That check misses most of what a new tab costs: the terminal's `/usr/bin/login` step when it uses one (~45ms), the first prompt's precmd hooks and starship render (~20ms), and cold-cache runs (~270ms). It also shows no breakdown, so there is no way to tell which part of the config is responsible. A user needs one command that shows where the time goes.

## What Changes

- Add `zsh-profile`, an autoloaded function in `~/.config/zsh/functions/`, that a user runs on demand. It never runs on its own.
- It reports, as a readable table:
  - total time for a new tab to show its first prompt (median and p90 over several runs, against the 100ms budget), including the `login` step when the terminal starts shells through it;
  - a per-section breakdown of `.zshenv` and `.zshrc` (compinit, mise, starship, plugins, …), including time spent in subprocesses and `eval`, which `zprof` does not show;
  - the cost paid at the first prompt and on every Enter: each precmd hook, and starship's slowest modules in the current directory;
  - health checks that explain slowness: compdump age and whether it is compiled, lines added to `~/.zprofile` by installers, duplicate or long PATH, missing `~/.hushlogin`.
- Add lightweight section markers to `.zshrc` and `.zshenv` that record timestamps only when the profiler starts the shell (`ZSH_PROFILE` set). Normal shells pay effectively nothing.
- Replace the README's startup one-liner with `zsh-profile`.

Out of scope: speeding up startup itself (caching `mise activate`, compiling the compdump, fixing the daily compinit refresh, adding `~/.hushlogin`). The profiler will point at these; fixing them is a separate change.

## Capabilities

### New Capabilities
- `shell-profiler`: an on-demand command that measures how long a new terminal tab takes to reach its first prompt and breaks that time down by startup section, per-prompt hook and known slowness causes.

### Modified Capabilities
<!-- None: the shell capability from setup-dotfiles has not been archived into openspec/specs yet. -->

## Impact

- New file: `zsh/.config/zsh/functions/zsh-profile` (autoloaded like `loc`).
- `zsh/.zshrc`, `zsh/.zshenv`: section markers, no change in behaviour.
- `README.md`: "Startup time" section points at `zsh-profile`.
- No new Homebrew dependencies. Uses zsh built-ins (`zsh/datetime`), `script` for a real pty, and `starship timings`. Uses `zsh-bench` for a deeper measurement only if it is already installed.
