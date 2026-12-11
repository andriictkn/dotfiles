# Design

## Context

See proposal.md for why. The target is a freshly installed Mac with Homebrew; nothing from the previous setup is migrated.

- The terminal is Rex; Terminal.app may still be used occasionally.
- macOS's `/etc/zshrc` sets small history defaults that `.zshrc` must override, and `/etc/zprofile` runs `path_helper`, which moves system directories ahead of Homebrew's for login shells, so `.zshrc` puts them back in front.
- Docker Desktop and other installers append their own PATH lines to `~/.zprofile`; those are left to the installers, and `typeset -U path` drops any duplicates.

## Goals / Non-Goals

**Goals:**
- Every file in the shell's startup path is small and readable; no plugin framework.
- Nothing in the startup path spawns a subprocess that could be replaced by a static value or a cached file.

**Non-Goals:**
- Supporting Linux, though nothing should needlessly rule it out (no hardcoded `/opt/homebrew` beyond one place).
- Managing macOS system settings (`defaults write`), apps, or fonts.

## Decisions

### Repository layout: one stow package per tool

```
Brewfile
bootstrap.sh
uninstall.sh
.stowrc     --target=~ --no-folding
zsh/        .zshenv  .zshrc  .config/zsh/{functions/,aliases.zsh}
mise/       .config/mise/config.toml
starship/   .config/starship.toml
git/        .gitconfig
```

`stow --target="$HOME" zsh mise starship git`. Each folder mirrors `~`, so a file's destination is obvious from its path, and `stow -D <pkg>` removes one tool's links cleanly.
Alternatives: a plain `install.sh` with `ln -s` (no dependency, but hand-written link and unlink logic); chezmoi (templates and secrets for many machines, more than one Mac needs).

### Startup order

`.zshenv` (every zsh, including scripts) holds only static exports: Homebrew prefix variables written out rather than `eval "$(brew shellenv)"`, PATH additions (`~/.local/bin`), `SHELL_SESSIONS_DISABLE=1`, and sourcing `~/.private-env`.

`.zshrc` (interactive only), in order:
1. History options.
2. `fpath` additions: zsh-completions, the Bun completion cache, `~/.config/zsh/functions`; every file in that folder is `autoload`ed, so a function costs nothing until first used.
3. `compinit`, re-checking the dump (`-C` skip) unless it is older than 24 hours.
4. `mise activate zsh`.
5. zsh-autosuggestions, then the smart Tab and Shift-Tab bindings, then Up/Down prefix search.
6. fzf key bindings.
7. starship init.
8. fast-syntax-highlighting last, as it requires.

### mise for Node, Java and Bun

mise replaces nvm and SDKMAN with one tool, reads `.nvmrc` / `.node-version` / `.java-version` / `.bun-version` natively (enabled with `idiomatic_version_file_enable_tools`), and costs a few milliseconds through `mise activate` with no lazy-loading stubs. Global `~/.config/mise/config.toml`: `node = "lts"`, `java = "temurin-25"`, `bun = "latest"`, and `activate_shims = false` so only the active version's directory is on PATH.
Alternative: nvm and SDKMAN, each lazy-loaded behind stub functions plus a `cd` hook for `.nvmrc`. More shell code, two loaders, and the same Homebrew `node` conflict to resolve.
Bun is managed the same way as Node and Java: a default from the global config, and projects pin their own. (A Homebrew Bun was considered; it would be a single global version, and the `oven-sh/bun` tap needs `brew trust` first.)

### Typing aids: three plugins, sourced directly from Homebrew

zsh-autosuggestions with `ZSH_AUTOSUGGEST_STRATEGY=(history completion)`, zsh-completions (fpath only, no runtime cost) and fast-syntax-highlighting, each sourced from `$HOMEBREW_PREFIX/share`. No plugin manager: three `source` lines don't need one, and brew updates them.
Alternatives: zsh-autocomplete (live menu; takes over Tab and arrows, conflicts with autosuggestions); zsh-syntax-highlighting (the old setup's choice; slower on long or pasted lines); antidote (fine, but nothing to manage yet).

### Smart Tab

A small ZLE widget bound to Tab: if `$POSTDISPLAY` (the shown suggestion) is non-empty, call `autosuggest-accept`; otherwise call `expand-or-complete`. Shift-Tab (`^[[Z`) is bound to plain completion. The widget must be registered so zsh-autosuggestions doesn't wrap it as a "modify" widget that clears the suggestion first.

### Bun completions cached

`bun completions` output is written once into a file in `fpath` by the bootstrap (and refreshable by re-running it), rather than generated at every startup. Its output is a script that ends with `compdef _bun bun`, so the bootstrap strips that tail and appends `_bun "$@"` to make it an autoloadable function; otherwise the first Tab completes nothing.

### History

`HISTFILE=~/.zsh_history`, `HISTSIZE=SAVEHIST=100000`, options `SHARE_HISTORY`, `EXTENDED_HISTORY`, `HIST_IGNORE_ALL_DUPS`, `HIST_IGNORE_SPACE`, `HIST_REDUCE_BLANKS`. `SHELL_SESSIONS_DISABLE=1` in `.zshenv` stops Terminal.app's per-tab history if Terminal.app is ever used.

### Bootstrap behaviour

`bootstrap.sh`: check Homebrew exists → `brew bundle --file=Brewfile` → `stow` each package (`--no-folding`, so tools writing into `~/.config` or `~/.local` never write into the repo); stow checks every target first and changes nothing if any existing file is in the way, naming it → ask for the git name and email if `~/.gitconfig.local` lacks them → `mise install` → write the Bun completion cache. It never deletes or rewrites existing files.

### Uninstall

`uninstall.sh` removes only links that resolve to this repository's files (checked with `-ef`), then folders those removals left empty (which `stow -D` leaves behind), then `~/.cache/zsh`, which holds only generated files. It asks, default no, before removing `~/.gitconfig.local`, mise's data, state and cache folders, and the Brewfile's formulae that are installed; `--yes` answers yes to all, and without a terminal the optional steps are skipped. `~/.zsh_history` and `~/.private-env` are never touched.
Alternative: `stow -D` plus a fixed list of folders to `rmdir` (shorter, but the list must be kept in step with the packages).

### `loc`

One function file, `~/.config/zsh/functions/loc`. It uses `git grep -I -c ''`, which counts lines per file and skips binaries; inside a repository it covers tracked files, and outside it uses `--no-index --exclude-standard` so `.gitignore`d folders like `node_modules` are skipped. Results are summed per extension (files without one as `(none)`) and sorted by lines. No extra package: git is already there.
Alternatives: cloc, tokei or scc (more languages, comments vs code, but another Homebrew package for an occasional count).

### Git config

Minimal `.gitconfig`: `init.defaultBranch = main`, `pull.rebase = true`, `push.autoSetupRemote = true`, and `[include] path = ~/.gitconfig.local`. No aliases. Name and email are not in the repository: the bootstrap asks for them and writes them to `~/.gitconfig.local`. It asks only when that file lacks either value, so re-runs stay silent; with no terminal it prints the two `git config` commands instead.

## Risks / Trade-offs

- [Smart Tab accepts a suggestion when the user wanted a different completion] → Shift-Tab always completes; deleting back is one keystroke away.
- [Stow refuses to link over a real file (e.g., an existing `~/.gitconfig`)] → bootstrap stops and names the file; the user moves it aside and re-runs.
- [IDEs (IntelliJ) don't see mise's Java] → README step: point the IDE at `mise where java`, or link it into `/Library/Java/JavaVirtualMachines` as mise documents.
- [A project's tooling calls `nvm use` directly] → mise reads `.nvmrc` already; install nvm for that project only if it is truly needed, not into the everyday shell.
- [The 100ms target is missed] → measure each step with `zprof`; compinit caching and the static Homebrew exports are the usual levers.
- [An installer appends PATH lines to `.zprofile`] → harmless duplicates on PATH (`typeset -U path` removes them).

## Setup Plan

1. On the new Mac: install Homebrew, clone the repository, run `bootstrap.sh`.
2. Open a new tab, check: startup time, `which -a node`, `java -version`, suggestions, Tab, Ctrl-R.
3. Point IDEs at mise's Java.
4. Uninstall: `uninstall.sh`.
