ZPLUGINDIR="${ZPLUGINDIR:-$XDG_DATA_HOME/zsh/plugins}"
_dotzsh_legacy_plugins="$ZDOTDIR/plugins"
typeset -a _dotzsh_plugin_repos=(
  zsh-users/zsh-autosuggestions
  zsh-users/zsh-history-substring-search
  jeffreytse/zsh-vi-mode
  zdharma-continuum/fast-syntax-highlighting
)

_dotzsh_plugin_entry() {
  local name=$1 base entry
  for base in "$ZPLUGINDIR" "$_dotzsh_legacy_plugins"; do
    entry="$base/$name/$name.plugin.zsh"
    if [[ -f "$entry" && -r "$entry" ]]; then
      print -r -- "$entry"
      return 0
    fi
  done
  return 1
}

zplugin-install() {
  local repo name target lock_fd staging result=0
  if ! command -v git >/dev/null; then
    print -u2 -- 'zplugin-install: Install git to download Zsh plugins.'
    return 127
  fi
  command mkdir -p -- "$ZPLUGINDIR" || return
  if ! zmodload zsh/system || ! : >> "$ZPLUGINDIR/.install.lock" ||
     ! zsystem flock -t 0 -f lock_fd "$ZPLUGINDIR/.install.lock"; then
    print -u2 -- "zplugin-install: Cannot lock $ZPLUGINDIR. Check permissions or retry after the other installation finishes."
    return 1
  fi
  {
    for repo in "${_dotzsh_plugin_repos[@]}"; do
      name=${repo:t}
      _dotzsh_plugin_entry "$name" >/dev/null && continue
      target="$ZPLUGINDIR/$name"
      if [[ -e "$target" || -L "$target" ]]; then
        print -u2 -- "zplugin-install: Check the incomplete plugin at $target before retrying."
        result=1
        continue
      fi
      staging=$(command mktemp -d "$ZPLUGINDIR/.install.XXXXXX") || return
      if ! command git clone --depth=1 "https://github.com/$repo" "$staging/repo" ||
         [[ ! -f "$staging/repo/$name.plugin.zsh" || ! -r "$staging/repo/$name.plugin.zsh" ]] ||
         ! command mv -- "$staging/repo" "$target"; then
        print -u2 -- "zplugin-install: Failed to install $name. Retry when GitHub is reachable."
        result=1
      fi
      command rm -rf -- "$staging"
      staging=
    done
  } always {
    [[ -z "$staging" ]] || command rm -rf -- "$staging"
    zsystem flock -u "$lock_fd"
  }
  return "$result"
}

zplugin-update() {
  local repo entry directory result=0
  if ! command -v git >/dev/null; then
    print -u2 -- 'zplugin-update: Install git to update Zsh plugins.'
    return 127
  fi
  for repo in "${_dotzsh_plugin_repos[@]}"; do
    entry=$(_dotzsh_plugin_entry "${repo:t}") || continue
    directory=${entry:h}
    print -r -- "Updating ${directory:t}..."
    command git -C "$directory" pull --ff-only || result=1
  done
  return "$result"
}

_dotzsh_load_plugins() {
  local repo name entry
  local -a missing=()
  for repo in "${_dotzsh_plugin_repos[@]}"; do
    name=${repo:t}
    if ! entry=$(_dotzsh_plugin_entry "$name"); then
      missing+=("$name")
    elif ! source "$entry"; then
      _dotzsh_warn "Could not load plugin $name. Check $entry."
    fi
  done
  if (( ${#missing} )); then
    _dotzsh_warn "Missing plugins: ${(j:, :)missing}. Run zplugin-install."
  fi
}

_dotzsh_load_plugins
unfunction _dotzsh_load_plugins
if (( $+functions[_dotzsh_bind_keys] )); then
  _dotzsh_bind_keys
fi
