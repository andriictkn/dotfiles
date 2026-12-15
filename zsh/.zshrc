# Interactive shells only. Keep it small: target is < 100ms to a prompt.

(( $+functions[_zt] )) || _zt() { }  # markers for zsh-profile, defined in .zshenv
_zt zshrc
# macOS's /etc/zprofile runs path_helper for login shells, which moves the
# system directories ahead of ours. Put ours back in front.
path=($HOME/.local/bin $HOMEBREW_PREFIX/bin $HOMEBREW_PREFIX/sbin $path)

_zsh_cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
[[ -d $_zsh_cache/completions ]] || mkdir -p $_zsh_cache/completions

# Source the output of `<cmd> <args>` from a file, regenerated only when the
# command's binary is newer than the file. Saves a subprocess per startup.
_cached_eval() {
  local name=$1 bin=${commands[$2]}
  local file=$_zsh_cache/$name.zsh
  [[ -n $bin ]] || return
  if [[ ! -s $file || $bin -nt $file ]]; then
    "${@:2}" >| $file
  fi
  source $file
}

_zt history
# --- History ---------------------------------------------------------------
HISTFILE=$HOME/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY          # write each command at once, read others' at the next prompt
setopt EXTENDED_HISTORY       # timestamps
setopt HIST_IGNORE_ALL_DUPS   # keep only the latest copy of a command
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE      # ` cmd` is not saved
setopt HIST_REDUCE_BLANKS

# --- Navigation ------------------------------------------------------------
setopt AUTO_CD                # type a directory (.., ~/dev) to cd into it

_zt completion
# --- Completion --------------------------------------------------------------
fpath=(
  $HOME/.config/zsh/functions
  $_zsh_cache/completions            # bun, written by bootstrap.sh
  $HOMEBREW_PREFIX/share/zsh-completions
  $HOMEBREW_PREFIX/share/zsh/site-functions
  $fpath
)
autoload -Uz compinit
_zcompdump=$_zsh_cache/zcompdump
# Full check (slow) at most once a day; otherwise trust the dump.
if [[ -n $_zcompdump(#qN.mh-24) ]]; then
  compinit -C -d $_zcompdump
else
  compinit -d $_zcompdump && touch $_zcompdump
fi
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

_zt functions
# Own functions: one file per function in ~/.config/zsh/functions, loaded on first use.
autoload -Uz $HOME/.config/zsh/functions/*(N-.:t)

[[ -r $HOME/.config/zsh/aliases.zsh ]] && source $HOME/.config/zsh/aliases.zsh

_zt mise
# --- Toolchains ----------------------------------------------------------------
# Not cached: its output embeds the PATH of the moment.
eval "$(mise activate zsh)"

_zt autosuggestions
# --- Typing aids ---------------------------------------------------------------
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh

_zt keys
# Tab: accept the shown suggestion, otherwise complete. Shift-Tab: always complete.
_smart_tab() {
  if [[ -n $POSTDISPLAY ]]; then
    zle autosuggest-accept
  else
    zle expand-or-complete
  fi
}
zle -N _smart_tab
ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(_smart_tab)  # don't let autosuggestions clear the suggestion first
bindkey '^I' _smart_tab
bindkey '^[[Z' expand-or-complete

# Up/Down: step through history entries that start with what is typed.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

_zt fzf
# Ctrl-R history, Ctrl-T file, Alt-C directory.
[[ -o zle ]] && source $HOMEBREW_PREFIX/opt/fzf/shell/key-bindings.zsh

_zt starship
# --- Prompt --------------------------------------------------------------------
_cached_eval starship starship init zsh --print-full-init

_zt highlighting
# Must be last.
source $HOMEBREW_PREFIX/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh

unset _zcompdump
_zt end

# zsh-profile's hook: records when the first prompt is drawn. Set only by it.
[[ -n $ZSH_PROFILE_HOOK ]] && source $ZSH_PROFILE_HOOK
