# Proposal

## Why

Setting up a new Mac takes four manual steps: install Homebrew from brew.sh, pick a folder, clone the repository, run `./bootstrap.sh`. A new Mac has no SSH key, so the clone has to be over https, and `bootstrap.sh` stops if Homebrew is missing. One command pasted into Terminal should do all of it.

## What Changes

- New `install.sh` at the repository root, run with
  `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/andriictkn/dotfiles/main/install.sh)"`.
  It refuses anything but macOS on Apple Silicon, asks where to clone the dotfiles (default `~/dev/dotfiles`), installs Homebrew if missing, clones over https (or pulls if that folder already holds this repository), runs the clone's `bootstrap.sh`, and prints where the dotfiles are and how to switch the remote to SSH.
- `DOTFILES_DIR` skips the question; without a terminal the default is used.
- `bootstrap.sh` installs Homebrew with the official installer when it is missing, instead of stopping.
- README "Install": the one-liner first, then the clone-location question and `DOTFILES_DIR`, a "download, read, then run" alternative, and the manual steps.

Out of scope: Intel Macs and Linux, SSH key setup, choosing a branch or fork from the command line, an uninstall one-liner.

## Capabilities

### New Capabilities
- `online-install`: setting up a Mac from a single command that fetches the installer from GitHub, asks where to clone the repository, and hands over to the bootstrap.

### Modified Capabilities
- `bootstrap`: a missing Homebrew is installed instead of stopping the run.

## Impact

- New file: `install.sh`.
- `bootstrap.sh`: Homebrew section.
- `README.md`: "Install" section.
- The `bootstrap` delta modifies a requirement added by `setup-dotfiles`, which is not archived yet; archive `setup-dotfiles` before this change.
- No new Homebrew packages. The installer needs only what macOS ships: bash, curl and (after Homebrew's Command Line Tools) git.
