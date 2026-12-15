#!/usr/bin/env bash
# Set up a new Mac with one command:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/andriictkn/dotfiles/main/install.sh)"
# Asks where to clone the dotfiles, installs Homebrew if missing, clones (or
# updates) the repository over https and runs its bootstrap.sh. Safe to run again.
#   DOTFILES_DIR=~/somewhere   clone there without asking
set -euo pipefail

REPO_URL=${DOTFILES_REPO:-https://github.com/andriictkn/dotfiles.git}
SSH_URL=git@github.com:andriictkn/dotfiles.git
DEFAULT_DIR="~/dev/dotfiles"

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# --- Platform -----------------------------------------------------------------
# .zshenv expects Homebrew in /opt/homebrew, which is Apple Silicon only.
[[ $(uname -s) == Darwin ]] || die "these dotfiles are for macOS only."
[[ $(uname -m) == arm64 ]] || die "these dotfiles are for Apple Silicon Macs only (uname -m: $(uname -m))."

# --- Where to clone -------------------------------------------------------------
dir=${DOTFILES_DIR:-}
if [[ -z $dir && -t 0 && -r /dev/tty ]]; then
  read -r -p "Clone the dotfiles to [$DEFAULT_DIR]: " dir </dev/tty
fi
dir=${dir:-$DEFAULT_DIR}
case $dir in
  "~" | "~/"*) dir=$HOME${dir#"~"} ;;
  /*) ;;
  *) dir=$HOME/$dir ;;
esac
[[ $dir == / ]] || dir=${dir%/}
show=$dir  # for messages
[[ $dir == "$HOME" || $dir == "$HOME"/* ]] && show="~${dir#"$HOME"}"

is_this_repo() {  # $1: directory; true if it is a clone of this repository
  local url
  [[ -e $1/.git ]] || return 1
  url=$(git -C "$1" remote get-url origin 2>/dev/null) || return 1
  url=${url%/}; url=${url%.git}
  [[ $url == */andriictkn/dotfiles || $url == *:andriictkn/dotfiles || $url == "${REPO_URL%.git}" ]]
}

if [[ -d $dir ]] && is_this_repo "$dir"; then
  action=pull
elif [[ ! -e $dir ]] || [[ -d $dir && -z $(ls -A "$dir") ]]; then
  action=clone
else
  die "$show already exists and is not a clone of andriictkn/dotfiles. Move it away or choose another directory."
fi

# --- Homebrew (brings git with the Command Line Tools) ---------------------------
BREW=$(command -v brew || echo /opt/homebrew/bin/brew)
if [[ ! -x $BREW ]]; then
  say "Installing Homebrew"
  [[ -t 0 ]] || export NONINTERACTIVE=1  # no terminal to answer its prompts
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  BREW=/opt/homebrew/bin/brew
  [[ -x $BREW ]] || die "Homebrew did not install; see its messages above."
fi
eval "$("$BREW" shellenv)"

# --- Clone or update ---------------------------------------------------------------
if [[ $action == pull ]]; then
  say "Updating $show"
  git -C "$dir" pull --ff-only ||
    die "could not update $show; sort out its local changes and run this again."
else
  say "Cloning the dotfiles to $show"
  mkdir -p "$(dirname "$dir")"
  git clone "$REPO_URL" "$dir"
fi

bash "$dir/bootstrap.sh"

say "Dotfiles are in $show"
printf '    To push over SSH later: git -C %s remote set-url origin %s\n' "$show" "$SSH_URL"
