# Disable command mode line highlight in zsh-vi-mode.
ZVM_VI_HIGHLIGHT_BACKGROUND=none
ZVM_VI_HIGHLIGHT_FOREGROUND=none
ZVM_VI_HIGHLIGHT_EXTRASTYLE=none

_dotzsh_bind_keys() {
  bindkey '^[[1;5C' forward-word
  bindkey '^[[1;5D' backward-word
  if zle -l _fzf_file_no_hidden >/dev/null; then
    bindkey '^F' _fzf_file_no_hidden
  fi
  if zle -l autosuggest-toggle >/dev/null; then
    bindkey '^\' autosuggest-toggle
  fi
  if zle -l history-substring-search-up >/dev/null; then
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
  fi
}

# Vi mode resets keymaps after sourcing. Restore the already initialized widgets.
zvm_after_init() {
  local map
  for map in viins vicmd; do
    if zle -l fzf-file-widget >/dev/null; then
      bindkey -M "$map" '^T' fzf-file-widget
    fi
    if zle -l fzf-history-widget >/dev/null; then
      bindkey -M "$map" '^R' fzf-history-widget
    fi
    if zle -l fzf-cd-widget >/dev/null; then
      bindkey -M "$map" '\ec' fzf-cd-widget
    fi
  done
  if zle -l fzf-completion >/dev/null; then
    bindkey '^I' fzf-completion
  fi
  _dotzsh_bind_keys
}
