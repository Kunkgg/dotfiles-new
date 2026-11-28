# Prevent Python virtualenv from changing the prompt.
export VIRTUAL_ENV_DISABLE_PROMPT=1
FUNCNEST=100
_dotzsh_init starship 'the custom prompt' init zsh || :
