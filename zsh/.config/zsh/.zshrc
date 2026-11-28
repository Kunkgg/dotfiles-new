# Collect optional-feature warnings and print them together after startup.
typeset -a _dotzsh_warnings=()
_dotzsh_warn() {
  _dotzsh_warnings+=("$1")
}

_dotzsh_init() {
  local tool=$1 feature=$2 code
  shift 2
  if ! command -v "$tool" >/dev/null; then
    _dotzsh_warn "Install $tool for $feature."
  elif ! code=$(command "$tool" "$@" 2>/dev/null) || ! eval "$code"; then
    _dotzsh_warn "$tool could not initialize $feature. Check the installed version."
  else
    return 0
  fi
  return 1
}

HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS

_dotzsh_history_dir="$XDG_STATE_HOME/zsh"
_dotzsh_history_file="$_dotzsh_history_dir/history"
if command mkdir -p -- "$_dotzsh_history_dir" 2>/dev/null &&
   [[ -d "$_dotzsh_history_dir" && -w "$_dotzsh_history_dir" && -x "$_dotzsh_history_dir" ]] &&
   { [[ ! -e "$_dotzsh_history_file" && ! -L "$_dotzsh_history_file" ]] ||
     [[ -f "$_dotzsh_history_file" && -w "$_dotzsh_history_file" ]]; }; then
  HISTFILE=$_dotzsh_history_file
else
  unset HISTFILE
  _dotzsh_warn "History is in memory only. Check $_dotzsh_history_file."
fi
unset _dotzsh_history_dir _dotzsh_history_file

setopt AUTOCD NOBEEP NUMERIC_GLOB_SORT
if [[ -t 0 ]] && _dotzsh_tty=$(command tty); then
  export GPG_TTY=$_dotzsh_tty
fi
unset _dotzsh_tty

# Tool paths need to be in place before completion and feature checks.
if [[ -z ${PNPM_HOME:-} ]]; then
  if [[ $OSTYPE == darwin* && -d "$HOME/Library/pnpm" && ! -d "$XDG_DATA_HOME/pnpm" ]]; then
    export PNPM_HOME="$HOME/Library/pnpm"
  else
    export PNPM_HOME="$XDG_DATA_HOME/pnpm"
  fi
fi
[[ ! -d "$PNPM_HOME" ]] || path=("$PNPM_HOME" "${path[@]}")
[[ ! -d "$PNPM_HOME/bin" ]] || path=("$PNPM_HOME/bin" "${path[@]}")
_dotzsh_julia_bin="${JULIAUP_BIN_DIR:-${JULIAUP_DEPOT_PATH:-$HOME/.juliaup}/bin}"
[[ ! -d "$_dotzsh_julia_bin" ]] || path=("$_dotzsh_julia_bin" "${path[@]}")
unset _dotzsh_julia_bin

if [[ -f "$HOME/.orbstack/shell/init.zsh" && -r "$HOME/.orbstack/shell/init.zsh" ]]; then
  source "$HOME/.orbstack/shell/init.zsh" || _dotzsh_warn 'OrbStack shell initialization failed.'
fi
_dotzsh_init fnm 'Node version switching' env --use-on-cd --shell zsh || :

autoload -Uz compinit
_dotzsh_cache_dir="$XDG_CACHE_HOME/zsh"
_dotzsh_dump="$_dotzsh_cache_dir/zcompdump"
if command mkdir -p -- "$_dotzsh_cache_dir" 2>/dev/null &&
   [[ -d "$_dotzsh_cache_dir" && -w "$_dotzsh_cache_dir" && -x "$_dotzsh_cache_dir" ]] &&
   { [[ ! -e "$_dotzsh_dump" && ! -L "$_dotzsh_dump" ]] ||
     [[ -f "$_dotzsh_dump" && -r "$_dotzsh_dump" ]]; }; then
  compinit -i -d "$_dotzsh_dump"
else
  _dotzsh_warn "Completion cache is unavailable. Check $_dotzsh_dump."
  compinit -i -D
fi
unset _dotzsh_cache_dir _dotzsh_dump

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
_dotzsh_init zoxide 'directory navigation' init zsh || :

for _dotzsh_module in fzf aliases bindings plugins prompt; do
  if [[ -f "$ZDOTDIR/$_dotzsh_module.zsh" && -r "$ZDOTDIR/$_dotzsh_module.zsh" ]]; then
    source "$ZDOTDIR/$_dotzsh_module.zsh"
  else
    _dotzsh_warn "Configuration file is unavailable: $ZDOTDIR/$_dotzsh_module.zsh"
  fi
done
unset _dotzsh_module

y() {
  local tmp cwd result
  if ! command -v yazi >/dev/null; then
    print -u2 -- 'y: Install yazi to use this function.'
    return 127
  fi
  tmp=$(mktemp -t 'yazi-cwd.XXXXXX') || return
  {
    command yazi "$@" --cwd-file="$tmp"
    result=$?
    if [[ -s "$tmp" ]]; then
      IFS= read -r -d '' cwd < "$tmp"
      if [[ "$cwd" != "$PWD" && -d "$cwd" ]]; then
        builtin cd -- "$cwd"
      fi
    fi
  } always {
    command rm -f -- "$tmp"
  }
  return "$result"
}

_dotzsh_julia_completion="${JULIA_DEPOT_PATH%%:*}"
_dotzsh_julia_completion="${_dotzsh_julia_completion:-$HOME/.julia}/juliaup/completions/zsh.zsh"
if (( $+functions[compdef] )) && [[ -f "$_dotzsh_julia_completion" && -r "$_dotzsh_julia_completion" ]]; then
  source "$_dotzsh_julia_completion"
fi
unset _dotzsh_julia_completion
if (( $+functions[compdef] )) && command -v herdr >/dev/null; then
  _dotzsh_init herdr 'completion' completion zsh || :
fi

if (( ${#_dotzsh_warnings} )); then
  print -u2 -- 'zsh: Some features need attention. See the Dotfiles zsh README for setup.'
  printf >&2 '  %s\n' "${_dotzsh_warnings[@]}"
fi
unset _dotzsh_warnings
unfunction _dotzsh_init _dotzsh_warn
