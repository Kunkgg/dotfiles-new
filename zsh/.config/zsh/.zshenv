# This file also runs for non-interactive Zsh invocations.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

typeset -U path
path=("$HOME/.local/bin" "${path[@]}")

# Make Homebrew tools available even in terminals that launch a non-login shell.
if [[ $OSTYPE == darwin* ]] && ! command -v brew >/dev/null; then
  if [[ -x /opt/homebrew/bin/brew ]]; then
    path=(/opt/homebrew/bin /opt/homebrew/sbin "${path[@]}")
  elif [[ -x /usr/local/bin/brew ]]; then
    path=(/usr/local/bin /usr/local/sbin "${path[@]}")
  fi
fi

if [[ -f "$HOME/.cargo/env" && -r "$HOME/.cargo/env" ]]; then
  source "$HOME/.cargo/env"
fi

# Share shell-neutral exports with Bash. Use the default location as a fallback.
if [[ -f "$XDG_CONFIG_HOME/shell/env.sh" && -r "$XDG_CONFIG_HOME/shell/env.sh" ]]; then
  source "$XDG_CONFIG_HOME/shell/env.sh"
elif [[ -f "$HOME/.config/shell/env.sh" && -r "$HOME/.config/shell/env.sh" ]]; then
  source "$HOME/.config/shell/env.sh"
fi

if [[ -z ${EDITOR:-} ]]; then
  if command -v nvim >/dev/null; then
    export EDITOR=nvim
  elif command -v vim >/dev/null; then
    export EDITOR=vim
  else
    export EDITOR=vi
  fi
fi
export VISUAL="${VISUAL:-$EDITOR}"

if [[ -z ${MANPAGER:-} ]]; then
  if command -v bat >/dev/null; then
    export MANPAGER='bat -l man -p'
  elif command -v batcat >/dev/null; then
    export MANPAGER='batcat -l man -p'
  fi
fi

if [[ -f "$ZDOTDIR/starship.toml" && -r "$ZDOTDIR/starship.toml" ]]; then
  export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$ZDOTDIR/starship.toml}"
fi
