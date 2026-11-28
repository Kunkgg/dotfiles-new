# Preserve the native commands when optional replacements are unavailable.
if command -v eza >/dev/null; then
  alias ls='eza --icons=always'
  alias ll='eza -lh --icons=always --git'
  alias la='eza -lah --icons=always --git'
  alias tree='eza --tree --icons=always'
  if (( $+functions[compdef] )); then
    compdef eza=ls
  fi
else
  alias ll='ls -lh'
  alias la='ls -lah'
  _dotzsh_warn 'Install eza for icons and Git status in directory listings.'
fi

if command -v bat >/dev/null; then
  alias cat='bat'
elif command -v batcat >/dev/null; then
  alias cat='batcat'
else
  _dotzsh_warn 'Install bat for highlighted file viewing and fzf previews.'
fi

if command -v rg >/dev/null; then
  alias grep='rg --color=auto'
else
  _dotzsh_warn 'Install ripgrep for the enhanced grep alias.'
fi
alias diff='diff --color=auto'
alias df='df -h'

# =========================================================
# Navigation
# =========================================================

alias -- -='cd -'  # -- prevents - being parsed as a flag; cd - jumps to previous directory

lf() {
  local tmp dir result
  if ! command -v lf >/dev/null; then
    print -u2 -- 'lf: Install lf to use this function.'
    return 127
  fi
  tmp=$(mktemp) || return
  {
    command lf -last-dir-path="$tmp" "$@"
    result=$?
    if [[ -s "$tmp" ]]; then
      dir=$(command cat -- "$tmp")
      if [[ -d "$dir" && "$dir" != "$PWD" ]]; then
        builtin cd -- "$dir"
      fi
    fi
  } always {
    command rm -f -- "$tmp"
  }
  return "$result"
}

# =========================================================
# Editor
# =========================================================

if command -v nvim >/dev/null; then
  alias vim='nvim'
else
  _dotzsh_warn 'Install neovim for the enhanced vim alias.'
fi

# =========================================================
# Git
# =========================================================

alias glog='PAGER="less -F -X" git log'                              # -F quit if one screen, -X no clear on exit
alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'

# wt <branch> [path] — create a git worktree and cd into it
# - path defaults to ../repo-branch alongside the current repo
# - creates the branch if it doesn't exist
wt() {
  local branch="${1:?Usage: wt <branch> [path]}"
  local repo_root repo_name worktree_path

  repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
    echo "wt: not inside a git repo" >&2
    return 1
  }
  repo_name=$(basename "$repo_root")

  # Use provided path, or default to ../repo-branch
  worktree_path="${2:-$(dirname "$repo_root")/${repo_name}-${branch}}"

  # Add worktree; if branch doesn't exist, create it (-b)
  if git show-ref --quiet --verify "refs/heads/${branch}"; then
    git worktree add "$worktree_path" "$branch"
  else
    git worktree add -b "$branch" "$worktree_path"
  fi && builtin cd "$worktree_path"
}

# =========================================================
# 电源管理
# =========================================================

# 切换禁止睡眠状态，沿用 pmset -b（电池供电）参数。
dis_sleep_toggle() {
  local current next
  current=$(command pmset -g | command awk '$1 == "SleepDisabled" { print $2 }')
  case "$current" in
    0) next=1 ;;
    1) next=0 ;;
    *)
      print -u2 -- 'dis_sleep_toggle: 无法读取 SleepDisabled 状态'
      return 1
      ;;
  esac

  sudo pmset -b disablesleep "$next" || return $?
  if (( next )); then
    print -r -- '已禁止睡眠（disablesleep=1）'
  else
    print -r -- '已恢复睡眠（disablesleep=0）'
  fi
}

# =========================================================
# Video
# =========================================================

alias stream='mpv av://v4l2:/dev/video4 --fullscreen --demuxer-lavf-o=input_format=mjpeg,framerate=30 --profile=low-latency --untimed'

# =========================================================
# skills
# =========================================================
alias skills='npx skills'

# claude
alias claude="claude --permission-mode auto"

