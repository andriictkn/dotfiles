# Tasks

## 1. Section markers

- [x] 1.1 In `zsh/.zshenv`, define `_zt` to append `<section> <EPOCHREALTIME>` to `$ZSH_PROFILE` when that variable is set, and as a no-op otherwise, and record the `zshenv` start. Verify that `ZSH_PROFILE=/tmp/t zsh -i -c exit` writes timestamps and that a plain `zsh -i -c exit` writes nothing.
- [x] 1.2 Add `_zt <name>` before each block of `zsh/.zshrc` (history, completion, functions, aliases, mise, autosuggestions, key bindings, fzf, starship, syntax highlighting), add `_zt end` at the end, and source `$ZSH_PROFILE_HOOK` when it is set. Verify that every section appears in the file from 1.1 in order, and that the median of 10 `zsh -i -c exit` runs stays within 2ms of the value before the change.

## 2. Measurement

- [x] 2.1 Create `zsh/.config/zsh/functions/zsh-profile` with argument parsing (`-n N`, `--json`, `-h`) and a check that `script` exists. Verify that `zsh-profile -h` prints usage after `stow` and that an unknown flag prints an error.
- [x] 2.2 Run N shells under `script -q /dev/null` with a last-position `precmd` hook that records the first-prompt time and exits. Compute the median and p90, and report the first run as cold. Verify the median is within about 10ms of the manual `script` measurement from the design's Context, and that `-n 20` runs 20 shells.
- [x] 2.3 Read the marker files from the runs and compute each section's median time, marking sections at or above 10ms. Verify that sections sum to the zsh startup time within 1ms and that mise is attributed about 30ms on this Mac.
- [x] 2.4 Walk the parent process chain to find the launching terminal and whether `/usr/bin/login` is in it, with no terminal names hardcoded and `$TERM_PROGRAM` only as a fallback. Print a `launched by: <terminal> via login|directly|unknown` header line. Verify the header from a tab of your terminal, and that `env -u TERM_PROGRAM zsh -ic zsh-profile` still names a launcher or prints "unknown".
- [x] 2.5 When `login` is in the chain, run each shell through `login -flp $USER <zsh> -l -i` and report the time from spawn to the first `.zshenv` marker as the login step; fall back to direct runs and show "not measured" on failure. Verify that the step shows a value in a tab started through login, and is absent when run from a shell not started through it (for example, `zsh -ic zsh-profile` started by a direct-launch terminal, or by a script under `script -q /dev/null`).
- [x] 2.6 In one profiled shell, time each `precmd_functions` entry and the starship render, and list `starship timings` modules taking 1ms or more for the invoking directory. Verify that running it inside this repo lists the git modules.

## 3. Health checks

- [x] 3.1 Add the compdump (age, `.zwc` present), `~/.zprofile` and `~/.zlogin` line counts, PATH duplicates and count, and `~/.hushlogin` (login shells only) checks, each printing OK, WARN or INFO with one line of explanation. Verify each by temporarily creating the condition (for example, a duplicate PATH entry in a subshell) and seeing the expected status, and confirm that no files change.

## 4. Output

- [x] 4.1 Print the report as ASCII-only text at most 72 columns wide: a header with the total against 100ms, then the NEW TAB, ZSH SECTIONS, PER PROMPT and CHECKS blocks. Exit with status 0. Verify with `zsh-profile | awk 'length > 72'`, which prints nothing, and with `LC_ALL=C grep -P '[^\x00-\x7F]'`, which finds nothing.
- [x] 4.2 Implement `--json` with the same data and nothing else on stdout. Verify that `zsh-profile --json | python3 -m json.tool` succeeds.
- [x] 4.3 Replace the README's "Startup time" one-liner with `zsh-profile`, a short sample of its output and one line on each block. Verify that the README command runs as written.

## 5. Integration check

- [x] 5.1 Open a new tab in your terminal and run `zsh-profile`. Check that the `launched by` line matches how that terminal starts shells, that the new-tab total roughly matches the felt delay, that the largest sections match the design's Context, and that the median of `zsh -i -c exit` without profiling is unchanged from before group 1.
