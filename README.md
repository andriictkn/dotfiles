# dotfiles

A small, fast zsh setup for macOS: suggestions from history, a smart Tab key, fuzzy search, a starship prompt, and mise for Node, Java and Bun. Each folder is linked into `~` with [GNU stow](https://www.gnu.org/software/stow/).

<img width="1606" height="1570" alt="image" src="https://github.com/user-attachments/assets/371da00a-12d8-460c-baab-9e4be466ebef" />


## Install

On an Apple Silicon Mac, paste into Terminal:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/andriictkn/dotfiles/main/install.sh)"
```

It asks where to clone the dotfiles (Enter for `~/dev/dotfiles`; `~/…` and paths relative to your home folder work too), installs [Homebrew](https://brew.sh) if it is missing, clones this repository over https and runs its `bootstrap.sh`. To skip the question, set the folder first:

```bash
DOTFILES_DIR=~/code/dotfiles /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/andriictkn/dotfiles/main/install.sh)"
```

If that folder already holds this repository, it is updated with `git pull --ff-only`; any other non-empty folder is left alone and the installer stops. At the end it prints the command to switch the clone to SSH once you have a key.

To read the script before running it:

```bash
curl -fsSLo install.sh https://raw.githubusercontent.com/andriictkn/dotfiles/main/install.sh
less install.sh
bash install.sh
```

Or by hand: clone this repository anywhere, then run `./bootstrap.sh` in it. It installs Homebrew if needed.

`bootstrap.sh` installs the `Brewfile`, links the config into `~`, asks for your git name and email, installs Node, Java and Bun, and caches Bun's completions. It never overwrites a file: if one is in the way, it names it and stops. Running it again is safe; do so after upgrading Bun to refresh its completions.

## What's inside

| Folder | Becomes | For |
|---|---|---|
| `zsh/` | `~/.zshenv`, `~/.zshrc`, `~/.config/zsh/` | PATH, history, completion, typing aids, prompt. Functions go one per file in `~/.config/zsh/functions`, aliases in `~/.config/zsh/aliases.zsh`. |
| `mise/` | `~/.config/mise/config.toml` | Default Node LTS, Java Temurin 25, latest Bun. |
| `starship/` | `~/.config/starship.toml` | Prompt: directory, git, tool versions, red `❯` after a failure. |
| `git/` | `~/.gitconfig`, `~/.config/git/ignore` | `main` branch, rebase on pull, push sets upstream. Files ignored in every repository, such as `.DS_Store`. |

Not in the repository:

- `~/.gitconfig.local`: your git name and email.
- `~/.private-env`: secrets as `export NAME=value` lines, loaded when present.
- `~/.local/bin`: personal scripts, on PATH.

## Keys

| Key | Action |
|---|---|
| Tab | Accept the suggestion, or complete if there is none |
| Shift-Tab | Complete |
| Up / Down | History entries starting with what you typed |
| Ctrl-R | Search history |
| Ctrl-T | Insert a file path |
| Alt-C | Change into a directory |

Type a directory on its own to go there: `..`, `../..`, `~/dev`.

History keeps 100,000 commands, shared across tabs. Start a command with a space to keep it out.

## Tool versions

A project pins its own versions with `.nvmrc`, `.node-version`, `.java-version`, `.bun-version` or `mise.toml`; they switch when you `cd` in. If mise says `missing: <tool>@<version>`, run `mise install` there.

IDEs need mise's Java pointed at by hand. Use the path from:

```bash
mise where java
```

## Commands

`loc` counts lines per file extension: tracked files in a git repository, otherwise files not ignored by `.gitignore`. Binary files are skipped.

```bash
loc ts tsx
```

## Startup time

A new tab should reach its prompt in under 100ms. To see where the time goes:

```bash
zsh-profile
```

It starts eleven shells in a pseudo-terminal, the way your terminal opens a tab, and prints:

- **NEW TAB**: time to the first prompt (median and p90 of ten runs, plus the cold first run), which program launched the shell, and the `login` step if your terminal uses one.
- **ZSH SECTIONS**: time per block of `.zshenv` and `.zshrc`, including subprocesses such as `mise activate`, then each precmd hook and the prompt render. `<` marks 10ms or more.
- **PER PROMPT**: what every Enter costs in the current directory, and starship's modules taking 1ms or more.
- **CHECKS**: things that slow a shell down over time, such as an uncompiled completion dump, lines installers added to `~/.zprofile`, or duplicate PATH entries.

```text
NEW TAB  time to first prompt: 117.7ms, median of 10 runs
  budget 100ms: over by 18ms
  launched by: <your terminal> via login
...
ZSH SECTIONS  median run, 117.7ms; < marks 10ms or more
  completion (compinit)                     15.4ms  ####### <
  mise                                      34.9ms  ################ <
...
```

`zsh-profile -n 20` measures more runs; `zsh-profile --json` prints the same data as JSON. Sections come from `_zt <name>` lines in `.zshenv` and `.zshrc`, which record a timestamp only while `zsh-profile` runs; add one above a new block to give it its own row.

## Uninstall

```bash
./uninstall.sh
```

It removes the links and caches, then asks before removing your git name and email, mise's Node, Java and Bun, and the Homebrew packages. `--yes` does all of it without asking. Your history and `~/.private-env` stay.
