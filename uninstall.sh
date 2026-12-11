#!/usr/bin/env bash
# Undo bootstrap.sh: remove the links into this repository and the generated
# caches; then, after asking, the git identity, mise's tools and the Homebrew
# packages. Never touches ~/.zsh_history or ~/.private-env.
#   ./uninstall.sh         ask before each optional step
#   ./uninstall.sh --yes   do every step without asking
set -euo pipefail

REPO=$(cd "$(dirname "$0")" && pwd)
PACKAGES=(zsh mise starship git)

say() { printf '==> %s\n' "$*"; }

yes_to_all=false
[[ ${1:-} == --yes ]] && yes_to_all=true
confirm() {  # $1: question; true if the answer is yes
  $yes_to_all && return 0
  [[ -t 0 && -r /dev/tty ]] || return 1
  local answer
  read -r -p "$1 [y/N]: " answer </dev/tty
  [[ $answer == [yY]* ]]
}

# --- Links --------------------------------------------------------------------------
# Only links that point into this repository. Unlike `stow -D`, this also
# removes the folders that become empty (e.g. ~/.config/zsh).
say "Removing links into $REPO"
for pkg in "${PACKAGES[@]}"; do
  while IFS= read -r file; do
    dest=$HOME/${file#"$REPO/$pkg/"}
    if [[ -L $dest && $dest -ef $file ]]; then
      rm "$dest"
      # Remove folders left empty, up to (not including) ~.
      dir=$(dirname "$dest")
      while [[ $dir != "$HOME" ]] && rmdir "$dir" 2>/dev/null; do dir=$(dirname "$dir"); done
    fi
  done < <(find "$REPO/$pkg" -type f)
done

# --- Generated files ------------------------------------------------------------------
say "Removing generated completions and caches (~/.cache/zsh)"
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

# --- Optional -------------------------------------------------------------------------
if [[ -e $HOME/.gitconfig.local ]] && confirm "Remove your git name and email (~/.gitconfig.local)?"; then
  rm "$HOME/.gitconfig.local"
fi

if confirm "Remove every Node, Java and Bun version installed by mise?"; then
  say "Removing mise's tools"
  rm -rf "$HOME/.local/share/mise" "$HOME/.local/state/mise" "$HOME/Library/Caches/mise"
fi

if command -v brew >/dev/null && confirm "Uninstall the Homebrew packages in Brewfile?"; then
  formulae=()
  while IFS= read -r f; do formulae+=("$f"); done < <(sed -nE 's/^brew "([^"]+)".*/\1/p' "$REPO/Brewfile")
  installed=()
  for f in "${formulae[@]}"; do brew list --formula "$f" &>/dev/null && installed+=("$f"); done
  if ((${#installed[@]})); then
    say "Uninstalling ${installed[*]}"
    brew uninstall "${installed[@]}"
  fi
fi

say "Done. ~/.zsh_history and ~/.private-env were left in place. Open a new terminal tab."
