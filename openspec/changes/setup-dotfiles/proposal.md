# Proposal

## Why

The previous shell setup took about 600ms to start, ran nvm and SDKMAN alongside a Homebrew `node`, and kept a hand-vendored copy of shell plugins. It is not being carried over: this setup targets a freshly installed Mac. A small, reproducible zsh setup gives a fast shell with history-driven suggestions and one-command setup.

## What Changes

- A `Brewfile` and `bootstrap.sh` that install everything and link the config into `~` with GNU stow, one stow package per tool, and an `uninstall.sh` that undoes it.
- A fresh zsh configuration (`.zshenv`, `.zshrc`) that starts in under 100ms, with no functions or aliases carried over from the previous setup.
- Typing aids: history-first autosuggestions, a smart Tab key (accepts a shown suggestion, otherwise completes), Shift-Tab for plain completion, extra completion definitions, syntax highlighting, and fzf history/file/directory search.
- Large, deduplicated history shared across terminal tabs in one file.
- mise manages Node, Java and Bun versions in place of nvm, SDKMAN, Homebrew `node` and the official Bun installer. Each has a default version and projects pin their own.
- A starship prompt.
- One new shell function, `loc`, counting lines of code per file extension, autoloaded so it costs nothing at startup.
- A minimal git config; the bootstrap asks for the git name and email and keeps them out of the repository.

Out of scope: Linux and Windows, zsh-autocomplete, atuin, line-count packages such as cloc or tokei, putting the `rex` command on PATH, migrating an existing setup (old links, profile lines, nvm, SDKMAN).

## Capabilities

### New Capabilities
- `bootstrap`: installing the packages and linking the configuration into the home directory on a freshly installed Mac, never overwriting existing files.
- `shell`: how zsh starts: PATH and environment, private secrets, history behaviour, startup time, and the prompt.
- `command-entry`: what happens while typing a command: autosuggestions, Tab and Shift-Tab, completion definitions, syntax highlighting, and fuzzy search.
- `toolchains`: which Node, Java and Bun are on PATH and how project version files select them.

### Modified Capabilities

None. The project has no specs yet.

## Impact

- New files in this repo: `Brewfile`, `bootstrap.sh`, `uninstall.sh`, stow packages `zsh/`, `mise/`, `starship/`, `git/`. `~/.local/bin` is on PATH for personal scripts but not managed by the repository.
- Home directory: `~/.zshenv`, `~/.zshrc`, `~/.config/zsh/`, `~/.config/mise/config.toml`, `~/.config/starship.toml`, `~/.gitconfig` become stow links; `~/.gitconfig.local` holds the git name and email.
- Homebrew packages: stow, mise, starship, fzf, zsh-autosuggestions, zsh-completions, zsh-fast-syntax-highlighting.
- IDEs need their JDK path pointed at mise's Java.
