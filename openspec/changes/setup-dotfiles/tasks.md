# Tasks

## 1. Repository skeleton and packages

- [x] 1.1 Create the stow package folders (`zsh/`, `mise/`, `starship/`, `git/`) mirroring `~`, and verify `stow --simulate --target="$HOME"` lists the expected links
- [x] 1.2 Write the `Brewfile` (stow, mise, starship, fzf, zsh-autosuggestions, zsh-completions, zsh-fast-syntax-highlighting) and verify `brew bundle check --file=Brewfile` passes after `brew bundle`
- [x] 1.3 Add `.gitignore` covering `.DS_Store` and any local-only files, and verify `git status` shows no stray files

## 2. Shell environment and history

- [x] 2.1 Write `zsh/.zshenv` with static Homebrew exports, PATH (`~/.local/bin`), `typeset -U path`, `SHELL_SESSIONS_DISABLE=1` and optional `~/.private-env`; verify with `zsh -c 'echo $PATH'` and with and without a test `~/.private-env`
- [x] 2.2 Write the history section of `zsh/.zshrc` (100k entries, shared, timestamps, no dups, leading-space ignore); verify a command run in one tab is reachable in another and ` echo secret` is not in `~/.zsh_history`
- [x] 2.3 Add cached `compinit` (re-checked once a day) with zsh-completions and `~/.config/zsh/functions` on `fpath`; verify `bun <Tab>` and `brew <Tab>` complete
- [x] 2.4 Add an empty `~/.config/zsh/aliases.zsh` loaded by `.zshrc`, and verify the shell starts with no old functions defined (`whence gback` finds nothing)
- [x] 2.5 Add `loc` to `~/.config/zsh/functions` and autoload that folder from `.zshrc`; verify it counts per extension in and outside a repository, skips binaries and ignored folders, filters by extension, and startup stays under 100ms

## 3. Toolchains

- [x] 3.1 Write `mise/.config/mise/config.toml` (`node = "lts"`, `java = "temurin-25"`, `bun = "latest"`) and add `mise activate zsh` to `.zshrc`; verify `node --version`, `java -version`, `bun --version` and `echo $JAVA_HOME` in `~`
- [x] 3.2 Verify project switching: a temp directory with `.nvmrc` containing `20` switches `node --version` to 20, one with `.bun-version` switches Bun, and leaving restores the defaults
- [x] 3.3 Generate the Bun completion file into `fpath` and verify `bun <Tab>` lists subcommands

## 4. Typing aids

- [x] 4.1 Source zsh-autosuggestions with the `(history completion)` strategy; verify typing a prefix of a previous command shows the dimmed rest
- [x] 4.2 Add the smart Tab widget and the Shift-Tab binding; verify Tab accepts `ls` → `ls -a` when suggested, completes branches when nothing is suggested, and Shift-Tab always completes
- [x] 4.3 Bind Up/Down to history prefix search; verify typing `docker` then Up only shows `docker…` entries
- [x] 4.4 Load fzf key bindings; verify Ctrl-R fuzzy-searches history, Ctrl-T inserts a file path and Alt-C changes directory
- [x] 4.5 Source fast-syntax-highlighting last; verify an unknown command shows in the error colour and an existing path is marked

## 5. Prompt and git

- [x] 5.1 Write `starship/.config/starship.toml` showing directory, git branch/status, Node/Java/Bun versions and a failure-coloured prompt symbol, and add `starship init zsh` to `.zshrc`; verify after `false` the symbol turns red and in a git repo the branch shows
- [x] 5.2 Write a minimal `git/.gitconfig` (`init.defaultBranch`, `pull.rebase`, `push.autoSetupRemote`, include of `~/.gitconfig.local`); verify `git config --global --list`

## 6. Bootstrap and docs

- [x] 6.1 Write `bootstrap.sh`: Homebrew check, `brew bundle`, `stow` each package, `mise install`, Bun completions; verify it stops with a message, changing nothing, when a real `~/.gitconfig` is in the way
- [x] 6.2 Run `bootstrap.sh` twice on an empty home folder and verify the second run succeeds with no changes
- [x] 6.3 Write `README.md`: setup command, what each package does, the key bindings, the `loc` command, the IDE JDK path step and uninstall; verify each command in it runs as written
- [x] 6.4 Make `bootstrap.sh` ask for the git name and email and save them to `~/.gitconfig.local`; verify the first run asks, a second run does not, and a run without a terminal prints the commands instead
- [x] 6.5 Write `uninstall.sh`: remove links into the repository and `~/.cache/zsh`, then ask before removing `~/.gitconfig.local`, mise's tools and the Brewfile packages (`--yes` for all); verify after bootstrap that default answers leave only the optional items, `--yes` removes them, and history and `~/.private-env` stay

## 7. Integration checks

- [ ] 7.1 Measure startup with ten `zsh -i -c exit` runs and verify the median is under 100ms (use `zprof` to find the cost if not)
- [ ] 7.2 On the new Mac, verify `which -a node` and `which -a bun` each list exactly one (mise's)

## Workflow follow-up

- Archive the change once the setup is in daily use and the checks above hold.
