# Spec Delta

## Purpose

The bootstrap installs Homebrew itself instead of stopping when it is missing.

## MODIFIED Requirements

### Requirement: One-command setup
Running the bootstrap script on an Apple Silicon Mac SHALL install Homebrew if it is missing, install every package the configuration needs and link every configuration package into the home directory.

#### Scenario: Fresh Mac
- **GIVEN** a Mac with Homebrew installed and this repository cloned
- **WHEN** the user runs the bootstrap script
- **THEN** all listed packages are installed
- **AND** each configuration file in the home directory is a link into the repository

#### Scenario: Missing Homebrew
- **GIVEN** a Mac without Homebrew and this repository cloned
- **WHEN** the user runs the bootstrap script
- **THEN** it runs the official Homebrew installer and continues with the packages and links

#### Scenario: Homebrew present
- **GIVEN** Homebrew is installed
- **WHEN** the user runs the bootstrap script
- **THEN** the Homebrew installer is not run
