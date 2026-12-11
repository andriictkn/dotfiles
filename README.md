# dotfiles

A small, fast zsh setup for macOS: suggestions from history, a smart Tab key, fuzzy search, a starship prompt, and mise for Node, Java and Bun. Each folder is linked into `~` with [GNU stow](https://www.gnu.org/software/stow/).

## Install

Install [Homebrew](https://brew.sh) (it brings git), clone this repository, then:

```bash
./bootstrap.sh
```

It installs the `Brewfile`, links the config into `~`, asks for your git name and email, installs Node, Java and Bun, and caches Bun's completions. It never overwrites a file: if one is in the way, it names it and stops. Running it again is safe; do so after upgrading Bun to refresh its completions.

## What's inside

| Folder | Becomes | For |
|---|---|---|
| `zsh/` | `~/.zshenv`, `~/.zshrc`, `~/.config/zsh/` | PATH, history, completion, typing aids, prompt. Functions go one per file in `~/.config/zsh/functions`, aliases in `~/.config/zsh/aliases.zsh`. |
| `mise/` | `~/.config/mise/config.toml` | Default Node LTS, Java Temurin 25, latest Bun. |
| `starship/` | `~/.config/starship.toml` | Prompt: directory, git, tool versions, red `❯` after a failure. |
| `git/` | `~/.gitconfig` | `main` branch, rebase on pull, push sets upstream. |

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

Should be under 100ms (median of ten runs):

```bash
for i in {1..10}; do /usr/bin/time zsh -i -c exit; done 2>&1 | awk '/real/ {print $1}' | sort -n | sed -n 5,6p
```

## Uninstall

```bash
./uninstall.sh
```

It removes the links and caches, then asks before removing your git name and email, mise's Node, Java and Bun, and the Homebrew packages. `--yes` does all of it without asking. Your history and `~/.private-env` stay.
