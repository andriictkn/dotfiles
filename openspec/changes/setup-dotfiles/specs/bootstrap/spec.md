# Spec Delta

## Purpose

Sets up a Mac from this repository with one command: installs the required packages and links the configuration into the home directory without destroying existing files.

## ADDED Requirements

### Requirement: One-command setup
Running the bootstrap script on a Mac with Homebrew SHALL install every package the configuration needs and link every configuration package into the home directory.

#### Scenario: Fresh Mac
- **GIVEN** a Mac with Homebrew installed and this repository cloned
- **WHEN** the user runs the bootstrap script
- **THEN** all listed packages are installed
- **AND** each configuration file in the home directory is a link into the repository

#### Scenario: Missing Homebrew
- **GIVEN** a Mac without Homebrew
- **WHEN** the user runs the bootstrap script
- **THEN** it stops before changing anything and says Homebrew is required

### Requirement: Safe to run again
Running the bootstrap script again SHALL succeed and leave the same result, without duplicating links or reinstalling packages that are already present.

#### Scenario: Second run
- **GIVEN** the bootstrap script has already run successfully
- **WHEN** the user runs it again
- **THEN** it finishes successfully and the home directory links are unchanged

### Requirement: Never overwrites existing files
The bootstrap script SHALL NOT delete or overwrite an existing file in the home directory; when one is in the way of a link, it SHALL link nothing and stop with a message naming the file.

#### Scenario: Real file in the way
- **GIVEN** `~/.gitconfig` is a regular file, not a link
- **WHEN** the user runs the bootstrap script
- **THEN** the script stops, names `~/.gitconfig`, and does not modify it

### Requirement: Uninstall
An uninstall script SHALL remove every link into this repository and the generated caches, and SHALL remove the git identity, the version manager's tools and the Homebrew packages only after the user agrees to each, or when run with `--yes`. It SHALL NOT remove the shell history or `~/.private-env`.

#### Scenario: Default answers
- **GIVEN** the bootstrap script has run
- **WHEN** the user runs the uninstall script and presses Enter at every question
- **THEN** no link into the repository remains in the home directory
- **AND** `~/.gitconfig.local`, the installed Node, Java and Bun, and the Homebrew packages are still present

#### Scenario: Everything
- **WHEN** the user runs the uninstall script with `--yes`
- **THEN** the links, caches, `~/.gitconfig.local`, the version manager's tools and the Brewfile's packages are removed
- **AND** `~/.zsh_history` and `~/.private-env` are still present

### Requirement: Git identity asked, not stored
The bootstrap script SHALL ask for the git user name and email when `~/.gitconfig.local` does not already set both, and SHALL save the answers to `~/.gitconfig.local`; the repository SHALL NOT contain a name or email.

#### Scenario: First run
- **GIVEN** `~/.gitconfig.local` does not exist
- **WHEN** the user runs the bootstrap script and types a name and email
- **THEN** `~/.gitconfig.local` holds them and `git` commits use them

#### Scenario: Already set
- **GIVEN** `~/.gitconfig.local` sets a name and email
- **WHEN** the user runs the bootstrap script
- **THEN** it does not ask again

#### Scenario: No terminal
- **WHEN** the bootstrap script runs without a terminal and no identity is saved
- **THEN** it finishes and prints the commands to set the name and email
