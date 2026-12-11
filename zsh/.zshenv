# Read by every zsh, including scripts. Static exports only: no subprocesses.

# Startup section markers for zsh-profile. `_zt <name>` records a timestamp
# only when zsh-profile starts the shell with ZSH_PROFILE set; otherwise it
# does nothing.
if [[ -n $ZSH_PROFILE ]]; then
  zmodload zsh/datetime
  _zt() { print -r -- "$1 $EPOCHREALTIME" >>| $ZSH_PROFILE }
else
  _zt() { }
fi
_zt zshenv

# Homebrew, written out instead of `eval "$(brew shellenv)"`.
# This is the one place the Homebrew prefix is hardcoded.
export HOMEBREW_PREFIX=/opt/homebrew
export HOMEBREW_CELLAR=$HOMEBREW_PREFIX/Cellar
export HOMEBREW_REPOSITORY=$HOMEBREW_PREFIX

typeset -U path fpath  # drop duplicate entries
path=(
  $HOME/.local/bin
  $HOMEBREW_PREFIX/bin
  $HOMEBREW_PREFIX/sbin
  $path
)
export PATH

[[ -z $MANPATH ]] || export MANPATH=":${MANPATH#:}"
export INFOPATH=$HOMEBREW_PREFIX/share/info:${INFOPATH:-}

# Keep one history file: stop Terminal.app's per-tab session history.
export SHELL_SESSIONS_DISABLE=1

# Private secrets, never committed.
if [[ -r $HOME/.private-env ]]; then
  source $HOME/.private-env
fi

# The time from here to the first .zshrc marker is spent in /etc/zprofile,
# ~/.zprofile and /etc/zshrc.
_zt system
