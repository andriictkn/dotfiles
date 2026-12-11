# Spec Delta

## Purpose

Defines how the interactive zsh shell starts: its environment, private secrets, history behaviour, startup time and prompt.

## ADDED Requirements

### Requirement: Fast startup
An interactive zsh shell SHALL be ready for input in under 100ms on the user's Mac, measured as the median of several `zsh -i -c exit` runs.

#### Scenario: Measuring startup
- **WHEN** the user runs `zsh -i -c exit` ten times after setup
- **THEN** the median run takes less than 100ms

### Requirement: Self-contained configuration
The shell SHALL load its configuration only from files linked from this repository, `~/.private-env` and Homebrew-installed packages; its own functions SHALL be autoloaded from `~/.config/zsh/functions` on first use.

#### Scenario: New Mac
- **GIVEN** a freshly installed Mac after the bootstrap script has run
- **WHEN** the user opens a new shell
- **THEN** it starts without errors

### Requirement: Line counts
The `loc` command SHALL print, per file extension, the number of files and lines of text under the current directory, with a total; inside a git repository it SHALL count tracked files only, elsewhere files not ignored by `.gitignore`, and it SHALL skip binary files. Given extensions as arguments, it SHALL count only those.

#### Scenario: Repository
- **GIVEN** a git repository with tracked `.ts` files and an ignored `node_modules`
- **WHEN** the user runs `loc`
- **THEN** a `ts` row and a total are printed, sorted by lines, and nothing under `node_modules` is counted

#### Scenario: Filter
- **WHEN** the user runs `loc ts tsx`
- **THEN** only `.ts` and `.tsx` files are counted

### Requirement: Private secrets stay out of the repository
The shell SHALL load `~/.private-env` when it exists and SHALL start normally when it does not; the file SHALL NOT be part of the repository.

#### Scenario: Secrets file present
- **GIVEN** `~/.private-env` exports `EXAMPLE_TOKEN`
- **WHEN** the user opens a new shell
- **THEN** `EXAMPLE_TOKEN` is set

#### Scenario: Secrets file absent
- **GIVEN** `~/.private-env` does not exist
- **WHEN** the user opens a new shell
- **THEN** it starts without errors

### Requirement: Personal scripts on PATH
The shell SHALL put `~/.local/bin` on PATH ahead of the system directories, without duplicates if an installer adds it again.

#### Scenario: Personal script
- **GIVEN** an executable script in `~/.local/bin`
- **WHEN** the user opens a new shell
- **THEN** the script runs by name

### Requirement: Large shared history
The shell SHALL keep at least 100,000 commands with timestamps in one history file, without duplicate entries, and share new commands across open terminal tabs.

#### Scenario: Command typed in another tab
- **GIVEN** two open terminal tabs
- **WHEN** the user runs a command in the first tab
- **THEN** the second tab can reach that command through history after its next prompt

#### Scenario: Repeated command
- **WHEN** the user runs the same command twice
- **THEN** history contains it once, at its latest position

### Requirement: Private commands not saved
A command typed with a leading space SHALL NOT be written to history.

#### Scenario: Token in a command
- **WHEN** the user runs ` export TOKEN=abc` with a leading space
- **THEN** the command does not appear in the history file

### Requirement: One history file in every terminal
History SHALL be written to the same single file regardless of terminal app, including Terminal.app's per-tab session feature.

#### Scenario: Terminal.app tab
- **WHEN** the user runs a command in Terminal.app
- **THEN** it is saved to the same history file Rex uses

### Requirement: Informative prompt
The prompt SHALL show the current directory, the git branch and status inside a repository, the active Node, Java or Bun version in a project that uses one, and whether the last command failed.

#### Scenario: Failed command
- **WHEN** the last command exits with a non-zero status
- **THEN** the prompt marks it visibly (for example, a red prompt symbol)

#### Scenario: Inside a git repository
- **WHEN** the current directory is in a git repository
- **THEN** the prompt shows the branch name
