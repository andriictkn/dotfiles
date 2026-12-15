# Tasks

## 1. Bootstrap installs Homebrew

- [x] 1.1 In `bootstrap.sh`, replace the "Homebrew is required" stop with a call to the official Homebrew installer (`NONINTERACTIVE=1` when there is no terminal), then `eval "$(/opt/homebrew/bin/brew shellenv)"`. Verify with `bash -n`, `shellcheck` if installed, and by running a copy whose installer URL and brew path point at a local stub: the stub runs when brew is missing and does not when it is present.

## 2. Installer

- [x] 2.1 Create `install.sh` with `say`/`die`, `set -euo pipefail`, and the macOS + `arm64` guard. Verify with a fake `uname` on PATH that `Linux` and `x86_64` each stop with their message and create nothing.
- [x] 2.2 Add the clone-location logic: `DOTFILES_DIR`, the `/dev/tty` question with `[~/dev/dotfiles]`, the no-terminal default, `~` expansion, home-relative paths, trailing `/` removal, `mkdir -p` of the parent. Verify each case against a throwaway `HOME` and a local `DOTFILES_REPO` whose `bootstrap.sh` is a stub: Enter, `~/…`, relative, `DOTFILES_DIR`, and stdin from `/dev/null`.
- [x] 2.3 Add the existing-directory handling: clone into a missing or empty directory, `git pull --ff-only` in a clone of this repository, stop on anything else. Verify an existing clone is pulled (a new commit in the source arrives), an unrelated non-empty directory is left byte-for-byte unchanged with a message, and a regular file at the path stops too.
- [x] 2.4 Install Homebrew when missing, run the clone's `bootstrap.sh`, and print the location and the `git remote set-url … git@github.com:andriictkn/dotfiles.git` hint. Verify the Homebrew installer is skipped on this Mac, the stub bootstrap runs from the chosen directory, and a second run changes nothing but the pull.

## 3. Documentation

- [x] 3.1 Rewrite the README "Install" section: the one-liner, the location question and `DOTFILES_DIR`, a "download, read, then run" alternative, and the manual steps. Verify every command in it matches the scripts.

## 4. Checks

- [x] 4.1 Run `bash -n` and `shellcheck` (if installed) on `install.sh` and `bootstrap.sh`, and `openspec validate add-online-installer --strict`.
