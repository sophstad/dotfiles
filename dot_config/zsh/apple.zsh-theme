function toon {
  echo -n "$"
}

autoload -Uz vcs_info colors add-zsh-hook
colors
setopt prompt_subst

# Fast (sync): branch/action only. Dirty markers are computed async below.
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:*' check-for-changes false
zstyle ':vcs_info:*' actionformats '%F{5}[%F{2}%b%F{3}|%F{1}%a'
zstyle ':vcs_info:*' formats       '%F{5}[%F{2}%b'

typeset -g _git_prompt_msg='' _git_dirty='' _git_dirty_fd=-1 _git_dirty_pid=0 _git_dirty_root=''

_render_git_prompt() {
  if [[ -n $vcs_info_msg_0_ ]]; then
    _git_prompt_msg="${vcs_info_msg_0_}${_git_dirty}%F{5}]%f "
  else
    _git_prompt_msg=''
  fi
}

_git_dirty_callback() {
  local fd=$1 msg='' root
  if ! IFS= read -r -u "$fd" msg 2>/dev/null; then
    zle -F "$fd" 2>/dev/null
    exec {fd}<&- 2>/dev/null
    (( fd == _git_dirty_fd )) && { _git_dirty_fd=-1; _git_dirty_pid=0; }
    return 0
  fi
  zle -F "$fd" 2>/dev/null
  exec {fd}<&- 2>/dev/null
  (( fd == _git_dirty_fd )) && { _git_dirty_fd=-1; _git_dirty_pid=0; }

  root=$(command git rev-parse --show-toplevel 2>/dev/null) || return 0
  [[ $root == $_git_dirty_root ]] || return 0

  _git_dirty=$msg
  _render_git_prompt
  zle reset-prompt 2>/dev/null
}

_theme_precmd() {
  # Cancel any in-flight check from the previous prompt.
  if (( _git_dirty_fd >= 0 )); then
    zle -F "$_git_dirty_fd" 2>/dev/null
    exec {_git_dirty_fd}<&- 2>/dev/null
    (( _git_dirty_pid > 0 )) && kill -TERM "$_git_dirty_pid" 2>/dev/null
    _git_dirty_fd=-1 _git_dirty_pid=0
  fi

  vcs_info  # sync, cheap (branch/action, no dirty scan)

  local root
  root=$(command git rev-parse --show-toplevel 2>/dev/null) || {
    _git_dirty='' _git_dirty_root=''
    _render_git_prompt
    return 0
  }

  # Keep previous markers while the async refresh runs; clear only on repo change.
  [[ $root == $_git_dirty_root ]] || _git_dirty=''
  _git_dirty_root=$root
  _render_git_prompt

  exec {_git_dirty_fd}< <(
    local staged='' unstaged=''
    command git -C "$root" diff --no-ext-diff --quiet          &>/dev/null || unstaged='%F{red}*'
    command git -C "$root" diff --no-ext-diff --cached --quiet &>/dev/null || staged='%F{yellow}+'
    print -r -- "${staged}${unstaged}"
  )
  _git_dirty_pid=$!
  disown "$_git_dirty_pid" 2>/dev/null
  if ! zle -F "$_git_dirty_fd" _git_dirty_callback 2>/dev/null; then
    exec {_git_dirty_fd}<&- 2>/dev/null
    (( _git_dirty_pid > 0 )) && kill -TERM "$_git_dirty_pid" 2>/dev/null
    _git_dirty_fd=-1 _git_dirty_pid=0
  fi
}

PROMPT='$ %{$fg[blue]%}%~/ %{$reset_color%}${_git_prompt_msg}%{$reset_color%}'

add-zsh-hook precmd _theme_precmd
