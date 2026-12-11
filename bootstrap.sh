#!/usr/bin/env bash
# Set up a Mac from this repository: install packages, link the config into ~,
# ask for the git identity, install toolchains. Safe to run again.
set -euo pipefail

REPO=$(cd "$(dirname "$0")" && pwd)
PACKAGES=(zsh mise starship git)
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
GIT_LOCAL="$HOME/.gitconfig.local"  # git name and email, kept out of the repository

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# --- Homebrew -----------------------------------------------------------------
BREW=$(command -v brew || echo /opt/homebrew/bin/brew)
if [[ ! -x $BREW ]]; then
  say "Installing Homebrew"
  [[ -t 0 ]] || export NONINTERACTIVE=1  # no terminal to answer its prompts
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  BREW=/opt/homebrew/bin/brew
  [[ -x $BREW ]] || die "Homebrew did not install; see its messages above."
fi
eval "$("$BREW" shellenv)"

say "Installing packages from Brewfile"
brew bundle --file="$REPO/Brewfile"

# --- Link packages ----------------------------------------------------------------
# stow changes nothing if any target is an existing file; it names the files.
say "Linking ${PACKAGES[*]} into ~"
(cd "$REPO" && stow "${PACKAGES[@]}") ||  # options in .stowrc
  die "move the files named above out of the way and run this again."

# --- Git name and email ----------------------------------------------------------------
ask() {  # $1: prompt; prints the answer
  local answer
  read -r -p "$1: " answer </dev/tty
  printf '%s' "$answer"
}
git_name=$(git config --file "$GIT_LOCAL" --get user.name || true)
git_email=$(git config --file "$GIT_LOCAL" --get user.email || true)
if [[ -z $git_name || -z $git_email ]]; then
  if [[ -t 0 && -r /dev/tty ]]; then
    say "Git name and email (saved to ~/.gitconfig.local)"
    while [[ -z $git_name ]]; do git_name=$(ask "  Name"); done
    while [[ $git_email != *@* ]]; do git_email=$(ask "  Email"); done
    git config --file "$GIT_LOCAL" user.name "$git_name"
    git config --file "$GIT_LOCAL" user.email "$git_email"
  else
    printf 'warning: no terminal to ask for your git name and email; set them with:\n' >&2
    printf '  git config --file ~/.gitconfig.local user.name "Your Name"\n' >&2
    printf '  git config --file ~/.gitconfig.local user.email "you@example.com"\n' >&2
  fi
fi

# --- Toolchains ------------------------------------------------------------------------
say "Installing Node, Java and Bun with mise"
(cd "$HOME" && mise install)

# --- Bun completions ----------------------------------------------------------------
# `bun completions` prints a script that registers _bun with compdef; turn it
# into an autoloadable function so the first Tab already completes.
mkdir -p "$CACHE/completions"
new=$(mktemp)
{ (cd "$HOME" && SHELL=zsh mise exec -- bun completions) | sed '/^if ! command -v compinit/,$d'; echo '_bun "$@"'; } >"$new"
if ! cmp -s "$new" "$CACHE/completions/_bun"; then
  say "Writing Bun completions"
  mv "$new" "$CACHE/completions/_bun"
  rm -f "$CACHE/zcompdump"  # pick up the new function at the next shell start
else
  rm "$new"
fi

say "Done. Open a new terminal tab to use the new shell."
