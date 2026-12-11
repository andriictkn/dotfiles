# Spec Delta

## Purpose

Defines what helps the user while typing a command: suggestions from history, Tab completion, syntax highlighting and fuzzy search.

## ADDED Requirements

### Requirement: Suggestions while typing
While the user types, the shell SHALL show a dimmed suggestion completing the line from the most recent matching history entry, falling back to completion when history has no match.

#### Scenario: History match
- **GIVEN** history contains `git push origin main`
- **WHEN** the user types `git pu`
- **THEN** `sh origin main` is shown dimmed after the cursor

#### Scenario: Enter ignores the suggestion
- **GIVEN** a suggestion is shown
- **WHEN** the user presses Enter
- **THEN** only the typed text runs

### Requirement: Tab accepts a shown suggestion
When a suggestion is shown, Tab SHALL accept it in full; when none is shown, Tab SHALL perform normal completion.

#### Scenario: Suggestion shown
- **GIVEN** the user typed `ls` and ` -a` is suggested
- **WHEN** the user presses Tab
- **THEN** the line becomes `ls -a`

#### Scenario: No suggestion shown
- **GIVEN** no suggestion is shown
- **WHEN** the user presses Tab after `git checkout fe`
- **THEN** normal completion offers matching branches

### Requirement: Shift-Tab always completes
Shift-Tab SHALL perform normal completion whether or not a suggestion is shown.

#### Scenario: Suggestion ignored
- **GIVEN** a suggestion is shown
- **WHEN** the user presses Shift-Tab
- **THEN** normal completion runs and the suggestion is not accepted

### Requirement: Broad completion coverage
Tab completion SHALL cover common command-line tools beyond those zsh ships with, including `bun`, `mise`, `brew` and `git`.

#### Scenario: Bun subcommands
- **WHEN** the user types `bun ` and presses Tab with no suggestion shown
- **THEN** Bun's subcommands are offered

### Requirement: Syntax highlighting
The command line SHALL be highlighted as the user types, distinguishing known commands from unknown ones and marking existing paths.

#### Scenario: Unknown command
- **WHEN** the user types a command that does not exist
- **THEN** it is shown in an error colour before Enter is pressed

### Requirement: Up arrow searches by prefix
Pressing Up after typing text SHALL step only through history entries that start with that text.

#### Scenario: Prefix search
- **GIVEN** the user typed `docker`
- **WHEN** the user presses Up
- **THEN** only history entries starting with `docker` are shown

### Requirement: Fuzzy search
Ctrl-R SHALL open a fuzzy search over all history, Ctrl-T a fuzzy file picker that inserts the chosen path, and Alt-C a fuzzy directory picker that changes into the chosen directory.

#### Scenario: Searching history
- **WHEN** the user presses Ctrl-R and types `rail dep`
- **THEN** history entries matching those words fuzzily are listed, and Enter puts the chosen one on the command line
