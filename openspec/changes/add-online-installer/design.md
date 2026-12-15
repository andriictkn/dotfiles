# Design

## Context

- `bootstrap.sh` expects to run from a clone, with Homebrew already present; it dies otherwise. Its prompts read `/dev/tty` and are skipped when stdin is not a terminal.
- `zsh/.zshenv` hardcodes the Homebrew prefix `/opt/homebrew`, so only Apple Silicon Macs are supported.
- `.stowrc` sets `--target=~`, so the clone can live anywhere.
- On a new Mac, `/usr/bin/git` is a stub that asks to install the Command Line Tools. The Homebrew installer installs them, so git is usable once Homebrew is.
- The repository is public at `https://github.com/andriictkn/dotfiles`, default branch `main`.

## Goals / Non-Goals

**Goals:**
- One command on a fresh Apple Silicon Mac leads to the same result as the manual steps.
- The user chooses where the clone goes; Enter accepts a sensible default.
- Running the command again is safe: it updates the clone and re-runs the idempotent bootstrap.
- Both scripts stay short and in the existing style (`say`/`die`, `set -euo pipefail`, prompts from `/dev/tty`).

**Non-Goals:**
- Intel Macs, Linux, or a Rosetta shell.
- Creating SSH keys or switching the remote automatically.
- Handling local changes in an existing clone beyond refusing a pull that is not a fast-forward.

## Decisions

### `bash -c "$(curl …)"`, not `curl | bash`

The command Homebrew itself uses. The script is downloaded completely before it starts, so a dropped connection cannot run half a script, and stdin stays the terminal, so `read` and the Homebrew installer's own prompts (sudo password, Enter to continue) work. Prompts still read from `/dev/tty` like `bootstrap.sh`.

### Platform guard from `uname`

`install.sh` stops unless `uname -s` is `Darwin` and `uname -m` is `arm64`, naming the reason. A Rosetta shell reports `x86_64` and is refused too, which is right: Homebrew would install into `/usr/local`, which `.zshenv` does not use. `bootstrap.sh` keeps no such guard; it is run by someone who already has the clone.

### Clone location

Order: `DOTFILES_DIR` if set (no question); otherwise, if stdin is a terminal and `/dev/tty` is readable, ask `Clone the dotfiles to [~/dev/dotfiles]:`; otherwise use the default silently. The answer is normalised once:
- empty → `~/dev/dotfiles`;
- `~` or `~/…` → `$HOME` plus the rest;
- absolute → as is;
- relative → under `$HOME` (the script may be started from any directory, and `~` is the user's mental anchor).

A trailing `/` is dropped and the parent directory is created with `mkdir -p`.

Default `~/dev/dotfiles`: next to the user's other projects in `~/dev`, which the installer creates if it is missing. Alternatives: `~/dev/dotfiles` (hidden, keeps `~` tidy, but easy to forget where the clone is) or `~/dotfiles` (visible, but one more folder at the top of `~`).

### Existing directory

| Target | Action |
|---|---|
| does not exist, or an empty directory | `git clone` over https |
| a git work tree whose `origin` is this repository | `git pull --ff-only` |
| anything else (a file, a non-empty folder, another repo) | stop with a message naming the path; touch nothing |

"This repository" means the `origin` URL, without a trailing `.git` or `/`, ends in `andriictkn/dotfiles` (so https and `git@github.com:` forms both match after the user switches to SSH) or equals `DOTFILES_REPO`. A failed pull (local changes, diverged history) stops with a message instead of merging.

`DOTFILES_REPO` (default `https://github.com/andriictkn/dotfiles.git`) lets tests clone from a local repository; it is not advertised in the README.

### Homebrew installation

Both scripts run the official installer when `brew` is not found on PATH or at `/opt/homebrew/bin/brew`:
`/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`,
then `eval "$(/opt/homebrew/bin/brew shellenv)"`. `install.sh` needs it before cloning (for git); `bootstrap.sh` needs it when run from a manual clone. The few duplicated lines keep each script standalone. The installer is interactive (sudo password); without a terminal it runs with `NONINTERACTIVE=1`, which Homebrew supports, and still needs sudo without a password.

### Handover and final message

`install.sh` runs `bash "$dir/bootstrap.sh"`, so the bootstrap from the freshly cloned or pulled revision does the rest. It then prints:

```
==> Dotfiles are in ~/dev/dotfiles
    To push over SSH later: git -C ~/dev/dotfiles remote set-url origin git@github.com:andriictkn/dotfiles.git
```

## Risks / Trade-offs

- [Running a script from the internet] → the README also gives "download, read, then run" and the manual steps. The script is fetched from the repository's own `main` branch over https.
- [Homebrew's installer changes its interface] → we call it exactly as brew.sh documents, without flags beyond `NONINTERACTIVE`.
- [The user answers with a folder that is another project] → it is non-empty and not this repository, so the script stops without touching it.
- [`git pull --ff-only` on a clone with local commits] → it fails, and the script says to sort out that clone; it never resets or merges.
- [Tests could touch the real checkout] → tests use `HOME`, `DOTFILES_DIR` and `DOTFILES_REPO` pointing at throwaway folders, and a stub bootstrap in the test repository.
