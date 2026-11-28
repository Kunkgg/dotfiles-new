# Complete the Homebrew environment for login shells.
if [[ $OSTYPE == darwin* ]] && command -v brew >/dev/null; then
  if _dotzsh_brew_env=$(command brew shellenv zsh); then
    eval "$_dotzsh_brew_env"
  fi
  unset _dotzsh_brew_env
fi
