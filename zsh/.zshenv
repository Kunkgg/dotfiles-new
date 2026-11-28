# Stow installs the package under ~/.config even with a custom XDG_CONFIG_HOME.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
if [[ -f "$XDG_CONFIG_HOME/zsh/.zshrc" && -r "$XDG_CONFIG_HOME/zsh/.zshrc" ]]; then
  export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
elif [[ -f "$HOME/.config/zsh/.zshrc" && -r "$HOME/.config/zsh/.zshrc" ]]; then
  export ZDOTDIR="$HOME/.config/zsh"
elif [[ -o interactive ]]; then
  print -u2 -- 'zsh: Dotfiles configuration is unavailable. Check the zsh package with stow -n -v -t "$HOME" zsh.'
fi

if [[ -n ${ZDOTDIR:-} && -f "$ZDOTDIR/.zshenv" && -r "$ZDOTDIR/.zshenv" && "$ZDOTDIR" != "$HOME" ]]; then
  source "$ZDOTDIR/.zshenv"
fi
