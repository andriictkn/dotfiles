# Design

## Context

- Terminals start shells in one of two ways. Some run `/usr/bin/login`, which then starts a login, interactive zsh (for example Terminal.app, iTerm2, Ghostty). Others start zsh directly (for example kitty, Alacritty, WezTerm). Without `~/.hushlogin`, `login` also looks up the last-login record. The profiler has to work for either path and must not depend on which terminal is in use.
- Measured on the user's Mac: `zsh -i -c exit` ~70ms; first prompt in a real pty ~92ms warm, ~270ms cold; `login` ~45ms. In `.zshrc`, `mise activate` (subprocess ~16ms plus first `hook-env` ~17ms) and `compinit -C` (~15ms) are the largest sections.
- `zprof` only sees shell functions. It cannot see `eval "$(cmd)"` subprocesses or plain `source` lines, which is where mise's cost sits.
- The config has no plugin manager, and `~/.config/zsh/functions/` already autoloads one function per file (`loc`).

## Goals / Non-Goals

**Goals:**
- One command, no new dependencies, readable in a narrow terminal.
- Measure what a new tab costs, not a proxy for it.
- Changing the profiled config must not need changes to the profiler: sections come from markers in the config files.

**Non-Goals:**
- Continuous or background measurement, or logging timings on every shell start.
- Profiling commands the user runs after the prompt appears.
- Profiling other shells or terminals that do not start zsh.

## Decisions

### Section markers, gated on `ZSH_PROFILE`

`.zshenv` opens with a small guard: when `ZSH_PROFILE` names a file, it loads `zsh/datetime` and defines `_zt <section>`, which appends `<section> <EPOCHREALTIME>` to that file. Otherwise `_zt` is defined as a no-op. Each block of `.zshrc` (history, completion, functions, aliases, mise, autosuggestions, key bindings, fzf, starship, syntax highlighting) starts with `_zt <name>`, and a final `_zt end` closes the last block. The profiler computes each section's time as the gap between consecutive markers, so subprocesses, `eval` and `source` are all counted.

Alternatives: `zprof`, which misses subprocesses and the largest cost here; `setopt xtrace` with a timestamped `PS4`, which needs no markers but produces thousands of lines that have to be grouped back into sections by line ranges, and those ranges drift as the file changes.

### Running real shells in a pty

The profiler runs each measurement in a fresh process under `script -q /dev/null`, so zsh has a real terminal, ZLE starts, and the first prompt is drawn. A `precmd` hook appended last, after the user's own hooks, records the first-prompt timestamp and exits. To make that possible, a profiling run sources `ZSH_PROFILE_HOOK` (set only by the profiler) after the `_zt end` marker. Each scenario is repeated (default 10, `-n` to change) and the profiler reports the median and p90. The first run is reported separately as a cold run.

When the profiler's own parent chain includes `/usr/bin/login`, every run goes through `login -flp $USER <zsh> -l -i`, the way such terminals start a tab, and the login step is the time from spawning `login` to the first `.zshenv` marker (it includes the few milliseconds any process start costs). If `login` cannot start a shell, the runs fall back to starting zsh directly and the step is shown as not measured. Alternative: time `login` separately and subtract a bare `zsh -f -c exit`, which measures a different process than the one that starts the tab.

### Launch path from the process tree, not terminal names

The profiler walks its own parent processes (`ps -o ppid=,comm=`) up to the first process outside the shell, `login` and wrapper shells, and reports that process's name as the terminal, plus whether `login` appeared on the way. Nothing in the profiler matches specific terminal names. Which checks and steps apply depends only on that chain, so a new terminal needs no change.

Alternative: `$TERM_PROGRAM`, which many terminals do not set and which the user can override. It is shown only as a fallback name when the process walk finds nothing.

Alternative: require `zsh-bench`, which is more exact but is not installed and not in the Brewfile. It is used for an extra `--deep` section only when it is on PATH.

### Per-prompt cost

The hook puts a marker before each `precmd_functions` entry, records the first prompt when the line editor starts, then accepts one empty line and records the next prompt, so the per-prompt block is a real second prompt (hooks that only run once drop out of it). The profiler then runs `starship timings` in the directory where `zsh-profile` was invoked and lists modules that take 1ms or more.

### Health checks

These are cheap read-only checks, each printing one line with OK, WARN or INFO:
- compdump age, and whether a `.zwc` sits beside it;
- non-empty lines in `~/.zprofile` and `~/.zlogin`, which installers often append;
- PATH entry count and duplicates;
- whether `~/.hushlogin` exists, but only when shells are started through `login`.

### Output

Plain text, ASCII only, at most 72 columns: a header with the total against the 100ms budget and a `launched by: <terminal> via login|directly` line, then the NEW TAB, ZSH SECTIONS, PER PROMPT and CHECKS blocks. Sections at or above 10ms are marked. `--json` prints the same data for scripts. The exit status is 0 even when over budget, since this is a report and not a test.

## Risks / Trade-offs

- [Marker overhead in every shell] → a no-op function call per section, microseconds in total, and no `zsh/datetime` load unless profiling.
- [Markers drift when `.zshrc` changes] → time between markers is attributed to the preceding section, so a new block without a marker shows up inside its neighbour and is never lost. The total stays exact.
- [`script` behaves differently on Linux] → macOS only, as in the rest of the repo. Detected and reported if `script` is missing.
- [Cold-run numbers are noisy] → shown as a single labelled value, not mixed into the median.
- [Running `login` as the user] → `login -f` for the current user needs no password on macOS. If it fails, the step is shown as "not measured" instead of failing the report.
