# Spec Delta

## Purpose

Lets the user see, on demand, how long a new terminal tab takes to reach its first prompt and which part of the shell configuration, prompt hooks or system setup is responsible.

## ADDED Requirements

### Requirement: On-demand profiler command
The shell SHALL provide a `zsh-profile` command that runs only when the user invokes it and prints a startup report to the terminal. It SHALL need no packages beyond those the dotfiles already install.

#### Scenario: Running the profiler
- **WHEN** the user runs `zsh-profile` in an interactive shell
- **THEN** a report is printed with a new-tab total, a per-section breakdown, the per-prompt cost and health checks
- **AND** the command exits with status 0

#### Scenario: Normal shells are unaffected
- **WHEN** a new tab opens and the user has not run `zsh-profile`
- **THEN** no timing data is collected or written and startup time does not measurably change

### Requirement: New-tab total
The report SHALL show the time from shell start to the first prompt being drawn, measured in a real terminal session, as the median and 90th percentile of repeated runs, and compare the median with the 100ms budget.

#### Scenario: Total against the budget
- **WHEN** the profiler runs with the default repeat count
- **THEN** the report shows the median and p90 time to first prompt from 10 runs and whether the median is within 100ms

#### Scenario: Custom repeat count
- **WHEN** the user runs `zsh-profile -n 20`
- **THEN** the total is computed from 20 runs

#### Scenario: Cold run shown apart
- **WHEN** the profiler finishes its runs
- **THEN** the first run's time is shown separately, labelled as a cold run, and left out of the median

### Requirement: Launch path
The report SHALL state which program started the shell and whether it went through the system `login` program, worked out from the running processes so that any terminal is handled without configuration.

#### Scenario: Terminal that uses login
- **WHEN** the user runs `zsh-profile` in a tab whose terminal starts shells through `/usr/bin/login`
- **THEN** the report header names that terminal and says it launched the shell via login

#### Scenario: Terminal that starts zsh directly
- **WHEN** the user runs `zsh-profile` in a tab whose terminal starts zsh without `login`
- **THEN** the report header names that terminal and says it launched the shell directly
- **AND** the login step and the last-login check are left out of the report

#### Scenario: Unknown launcher
- **WHEN** no terminal process can be identified from the running processes
- **THEN** the header says the launcher is unknown and the rest of the report is still printed

### Requirement: Login step
When the profiler's shell was started through the system `login` program, the report SHALL show the time that step adds to a new tab.

#### Scenario: Terminal starts shells through login
- **WHEN** the user runs `zsh-profile` in a tab that the terminal started through `/usr/bin/login`
- **THEN** the report lists the login step's time as part of the new-tab total

#### Scenario: Login cannot be measured
- **WHEN** timing the login step fails
- **THEN** the step is shown as not measured and the rest of the report is still printed

### Requirement: Per-section breakdown
The report SHALL break shell startup into the named sections of the startup files and show each section's time, including time spent in subprocesses and sourced files, so that the sections add up to the zsh startup time.

#### Scenario: Subprocess cost is attributed
- **WHEN** a section runs a command through `eval "$(...)"`
- **THEN** that command's run time is included in that section's time

#### Scenario: Slow sections stand out
- **WHEN** a section takes 10ms or more
- **THEN** it is marked in the report

#### Scenario: Unlabelled new code
- **WHEN** code is added to a startup file without its own section label
- **THEN** its time is counted in the preceding section and the total stays correct

### Requirement: Per-prompt cost
The report SHALL show the work done before every prompt: the time of each precmd hook, the prompt render time, and the prompt modules taking 1ms or more in the directory where the profiler was run.

#### Scenario: Prompt in a git repository
- **WHEN** the user runs `zsh-profile` inside a git repository
- **THEN** the per-prompt block lists each precmd hook's time and the prompt's slow modules, such as git status, for that directory

### Requirement: Health checks
The report SHALL include read-only checks for known causes of slow startup, each with an OK, WARN or INFO status and a one-line explanation, and SHALL change no files.

#### Scenario: Completion dump not compiled
- **WHEN** the completion dump has no compiled copy beside it
- **THEN** the checks show WARN for the completion dump and say so

#### Scenario: Installer lines in login files
- **WHEN** `~/.zprofile` or `~/.zlogin` contains non-empty lines
- **THEN** the checks show INFO with the number of lines and the file

#### Scenario: Last-login lookup
- **WHEN** shells start through `login` and `~/.hushlogin` does not exist
- **THEN** the checks show INFO that the last-login lookup runs for every tab

#### Scenario: Duplicate PATH entries
- **WHEN** PATH contains the same directory twice
- **THEN** the checks show WARN and name the directory

### Requirement: Machine-readable output
The profiler SHALL print the same measurements as JSON when run with `--json`, and print nothing else to standard output.

#### Scenario: JSON for scripts
- **WHEN** the user runs `zsh-profile --json`
- **THEN** standard output is one JSON document with the totals, sections, per-prompt timings and checks
