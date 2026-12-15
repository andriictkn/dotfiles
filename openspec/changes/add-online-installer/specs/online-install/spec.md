# Spec Delta

## Purpose

Sets up a Mac from a single command pasted into Terminal: fetches the installer from GitHub, asks where to put the repository, clones it and hands over to the bootstrap.

## ADDED Requirements

### Requirement: One-line install
The repository SHALL provide an `install.sh` that, run with `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/andriictkn/dotfiles/main/install.sh)"`, installs Homebrew if it is missing, clones the repository over https, runs that clone's bootstrap script, and finally prints where the dotfiles are and how to switch the remote to SSH.

#### Scenario: Fresh Mac
- **GIVEN** an Apple Silicon Mac without Homebrew or the repository
- **WHEN** the user runs the one-line command and presses Enter at the location question
- **THEN** Homebrew is installed, the repository is cloned to `~/dev/dotfiles` over https, and the bootstrap runs from that clone
- **AND** the last lines name `~/dev/dotfiles` and the `git remote set-url` command for SSH

#### Scenario: Homebrew already installed
- **GIVEN** Homebrew is installed
- **WHEN** the user runs the one-line command
- **THEN** the Homebrew installer is not run

### Requirement: Apple Silicon macOS only
The installer SHALL stop before changing anything, with a message saying why, when the system is not macOS or the processor is not Apple Silicon.

#### Scenario: Intel Mac
- **WHEN** the installer runs where `uname -m` reports `x86_64`
- **THEN** it stops with a message that only Apple Silicon Macs are supported and creates no files

#### Scenario: Linux
- **WHEN** the installer runs where `uname -s` reports `Linux`
- **THEN** it stops with a message that only macOS is supported and creates no files

### Requirement: Clone location asked
The installer SHALL ask where to clone the repository, reading the answer from the terminal, and SHALL show the default `~/dev/dotfiles` in the question. Empty input SHALL select the default; a leading `~` SHALL be expanded to the home directory; a relative path SHALL be taken relative to the home directory; missing parent directories SHALL be created. When `DOTFILES_DIR` is set, the installer SHALL use it without asking. When there is no terminal, it SHALL use the default without asking.

#### Scenario: Enter
- **WHEN** the user presses Enter at the question
- **THEN** the repository is cloned to `~/dev/dotfiles`

#### Scenario: Home-relative answer
- **WHEN** the user answers `~/code/dots`
- **THEN** `~/code` is created if needed and the repository is cloned to `~/code/dots`

#### Scenario: Relative answer
- **WHEN** the user answers `src/dots`
- **THEN** the repository is cloned to `~/src/dots`

#### Scenario: DOTFILES_DIR set
- **WHEN** the installer runs with `DOTFILES_DIR` set
- **THEN** no question is asked and the repository is cloned to that directory

#### Scenario: No terminal
- **WHEN** the installer runs without a terminal and without `DOTFILES_DIR`
- **THEN** no question is asked and the repository is cloned to `~/dev/dotfiles`

### Requirement: Existing directory respected
When the chosen directory already holds a clone of this repository, the installer SHALL update it with a fast-forward-only pull instead of cloning. When the chosen path exists and is anything else other than an empty directory, the installer SHALL stop with a message naming the path and SHALL NOT modify it.

#### Scenario: Existing clone
- **GIVEN** the chosen directory is a clone of this repository
- **WHEN** the installer runs
- **THEN** it pulls with `--ff-only` and runs the bootstrap from that directory

#### Scenario: Unrelated directory
- **GIVEN** the chosen directory exists, is not empty, and is not a clone of this repository
- **WHEN** the installer runs
- **THEN** it stops with a message naming the directory, runs no bootstrap, and leaves the directory's contents unchanged

#### Scenario: Run again
- **GIVEN** the installer has already completed
- **WHEN** the user runs the one-line command again with the same answer
- **THEN** the only changes are the pull and the bootstrap's own idempotent steps
