if command -v fzf >/dev/null; then
  if command -v fd >/dev/null; then
    _dotzsh_fd=fd
  elif command -v fdfind >/dev/null; then
    _dotzsh_fd=fdfind
  else
    _dotzsh_warn 'Install fd for faster fzf file search. Using built-in file search for now.'
  fi
  if [[ -n ${_dotzsh_fd:-} ]]; then
    export FZF_DEFAULT_COMMAND="${FZF_DEFAULT_COMMAND-$_dotzsh_fd --type f --hidden --strip-cwd-prefix}"
    export FZF_CTRL_T_COMMAND="${FZF_CTRL_T_COMMAND-$FZF_DEFAULT_COMMAND}"
  fi

  export FZF_DEFAULT_OPTS=${FZF_DEFAULT_OPTS-'
    --height=60%
    --layout=reverse
    --border=rounded
    --prompt="  "
    --pointer="  "
    --preview-window=right:65%:wrap:border-left
  '}

  typeset -a _dotzsh_fzf_preview=()
  if command -v bat >/dev/null; then
    _dotzsh_fzf_preview=(--preview 'bat --color=always --style=plain,numbers --line-range=:500 -- {}')
  elif command -v batcat >/dev/null; then
    _dotzsh_fzf_preview=(--preview 'batcat --color=always --style=plain,numbers --line-range=:500 -- {}')
  fi
  if (( ${#_dotzsh_fzf_preview} )); then
    export FZF_CTRL_T_OPTS="${FZF_CTRL_T_OPTS---preview '${_dotzsh_fzf_preview[2]}'}"
  fi

  _fzf_file_no_hidden() {
    local result
    result=$(
      if [[ -n ${_dotzsh_fd:-} ]]; then
        command "$_dotzsh_fd" --type f --strip-cwd-prefix
      else
        command find . -name '.*' ! -name . -prune -o -type f -print
      fi | command fzf "${_dotzsh_fzf_preview[@]}"
    ) || { zle reset-prompt; return 0; }
    [[ -z "$result" ]] || LBUFFER+="${(q)result}"
    zle reset-prompt
  }
  zle -N _fzf_file_no_hidden
fi

_dotzsh_init fzf 'fuzzy search keybindings and completion' --zsh || :
