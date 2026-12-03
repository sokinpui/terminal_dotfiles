#!/usr/bin/env bash
set -euo pipefail

if ! command -v zsh >/dev/null 2>&1 || ! command -v tmux >/dev/null 2>&1 || ! command -v direnv >/dev/null 2>&1; then
  apt-get update && apt-get install -y zsh tmux git direnv curl wget
fi
chsh -s "$(command -v zsh)" root

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mv "$target" "${target}.bak"
  fi
}

mkdir -p "$HOME/.config/direnv"

backup_if_exists "$HOME/.tmux.conf"
backup_if_exists "$HOME/.zshrc"
backup_if_exists "$HOME/.config/direnv/direnv.toml"
backup_if_exists "$HOME/.config/direnv/direnvrc"

cat <<'EOF' >"$HOME/.tmux.conf"
# -----------------------------------------------------------------------------
# Unbinds
# -----------------------------------------------------------------------------
unbind C-b
unbind C-h
unbind C-l
unbind c
unbind &
unbind '"'
unbind %

# -----------------------------------------------------------------------------
# Prefix & Reload
# -----------------------------------------------------------------------------
set -g prefix C-e
bind C-e send-prefix
bind C-l source-file ~/.tmux.conf \; display-message "Config reloaded"

# -----------------------------------------------------------------------------
# General Settings
# -----------------------------------------------------------------------------
if-shell '[ -x /bin/zsh ]' 'set-option -g default-shell /bin/zsh' 'set-option -g default-shell /usr/bin/zsh'

set -gq allow-passthrough on
set -s extended-keys on
set -g default-terminal "tmux-256color"
set -ag terminal-overrides ",xterm-256color:RGB,xterm-kitty:RGB,tmux-256color:RGB,screen-256color:RGB"

set-option -ga update-environment ' PATH'
set -g visual-activity off
set-option -g set-clipboard external

setw -g pane-base-index 1
set -g base-index 1
set -g renumber-windows on

set-option -g allow-rename on
set-window-option -g automatic-rename on
set-option -g automatic-rename-format '#{b:pane_current_path}'

set -s escape-time 0
set-option -g focus-events on
set -g message-style 'bold'

set -g visual-bell off
set -g visual-silence off
setw -g monitor-activity off
set -g bell-action none
setw -g window-status-bell-style 'bold'

set -g history-limit 10000
setw -g window-size latest
setw -g aggressive-resize on

# -----------------------------------------------------------------------------
# Mouse
# -----------------------------------------------------------------------------
set -g mouse on

# -----------------------------------------------------------------------------
# Appearance (Doom One inspired)
# -----------------------------------------------------------------------------
set-option -g status on
set-option -g status-interval 1
set-option -g status-position bottom
set-option -g status-keys vi
set-option -g status-style "fg=#abb2bf,bg=#282c34"

set-option -g status-left-length 40
set-option -g status-left "#[fg=colour51,bg=#282c34,bold] [#S] #[default]"

set-option -g status-right-length 40
set-option -g status-right ""

set-option -g status-justify left

set-window-option -g window-status-current-style "fg=#282c34,bg=#98c379,bold"
set-window-option -g window-status-current-format " #I:#W#F "

set-window-option -g window-status-style "fg=#abb2bf,bg=#282c34"
set-window-option -g window-status-format " #I:#W#F "

set-window-option -g window-status-separator "#[fg=#abb2bf] • "
set-window-option -g window-status-activity-style "fg=#e5c07b,bg=#282c34,bold"

# -----------------------------------------------------------------------------
# Pane Bindings
# -----------------------------------------------------------------------------
bind -n M-w kill-pane
bind -n M-delete kill-pane
bind-key -n C-q kill-pane

bind h select-pane -L
bind l select-pane -R
bind k select-pane -U
bind j select-pane -D

bind-key -T copy-mode-vi 'M-h' if -F '#{pane_at_left}' '' 'select-pane -L'
bind-key -T copy-mode-vi 'M-j' if -F '#{pane_at_bottom}' '' 'select-pane -D'
bind-key -T copy-mode-vi 'M-k' if -F '#{pane_at_top}' '' 'select-pane -U'
bind-key -T copy-mode-vi 'M-l' if -F '#{pane_at_right}' '' 'select-pane -R'

bind S splitw -v -c '#{pane_current_path}'
bind - splitw -v -c '#{pane_current_path}'
bind -n M-- splitw -v -c '#{pane_current_path}'

bind V splitw -h -c '#{pane_current_path}'
bind \\ splitw -h -c '#{pane_current_path}'
bind -n M-\' splitw -h -c '#{pane_current_path}'

# -----------------------------------------------------------------------------
# Window & Session Bindings
# -----------------------------------------------------------------------------
bind Enter new-window -c "#{pane_current_path}" -a
bind n new-window -c "#{pane_current_path}" -a
bind C-j new-window -c "#{pane_current_path}" -a
bind -n C-y new-window -c "#{pane_current_path}" -a
bind ^ last-window

bind r command-prompt -p "Rename window to: " "rename-window '%%'"

bind -r , select-window -t :-
bind -r -n M-, select-window -t :-
bind -r -n C-, select-window -t :-

bind -r . select-window -t :+
bind -r -n M-. select-window -t :+
bind -r -n C-. select-window -t :+

bind -r o rotate-window -D

bind-key -n M-left swap-window -t -1 \; select-window -t -1
bind-key -n M-right swap-window -t +1 \; select-window -t +1

bind-key -n C-s choose-tree -Zs

# -----------------------------------------------------------------------------
# Copy Mode (Vi)
# -----------------------------------------------------------------------------
bind -n M-\; copy-mode
bind m copy-mode

setw -g mode-keys vi
set -g mode-style "fg=white,bg=#5c6370"

bind -T copy-mode-vi v send -X begin-selection
bind -T copy-mode-vi C-v send -X rectangle-toggle
bind -T copy-mode-vi Space send-keys -X copy-selection-and-cancel
bind -T copy-mode-vi Enter send-keys -X copy-selection \; send-keys -X clear-selection
bind -T copy-mode-vi c send-keys -X copy-selection \; send-keys -X clear-selection
unbind -T copy-mode-vi MouseDragEnd1Pane

bind p paste-buffer

bind -T copy-mode-vi u send-keys -X halfpage-up
bind -T copy-mode-vi d send-keys -X halfpage-down
unbind -T copy-mode-vi C-u
unbind -T copy-mode-vi C-d
EOF

cat <<'EOF' >"$HOME/.zshrc"
# -----------------------------------------------------------------------------
# Environment & PATH
# -----------------------------------------------------------------------------
[ -f /etc/profile.d/docker-env.sh ] && source /etc/profile.d/docker-env.sh
export PATH="$HOME/.local/bin:/opt/conda/bin:$PATH"
export LANG=C.UTF-8
export LC_ALL=C.UTF-8
export PATH="$HOME/.local/bin:$PATH"

if [[ "$OSTYPE" == "darwin"* ]] && [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
  FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"
fi

set -o ignoreeof

# -----------------------------------------------------------------------------
# History
# -----------------------------------------------------------------------------
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt INC_APPEND_HISTORY
setopt EXTENDED_HISTORY

# -----------------------------------------------------------------------------
# Completion
# -----------------------------------------------------------------------------
zcache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$zcache_dir"
zcompdump_path="$zcache_dir/.zcompdump"

autoload -Uz compinit
if [[ -s "$zcompdump_path" ]]; then
  compinit -C -i -d "$zcompdump_path"
else
  compinit -i -d "$zcompdump_path"
fi

zstyle ':completion:*' completer _extensions _complete _approximate
zstyle ':completion:*' complete true
zstyle ':completion:alias-expension:*' completer _expand_alias
zstyle ':completion:*' group-name ''
zstyle ':completion:*:*:-command-:*:*' group-order aliases builtins functions commands
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$zcache_dir/.zcompcache"
zstyle ':completion:*' file-sort access
zstyle ':completion:*' insert-unambiguous no
zstyle ':completion:*' ignore-space yes

zmodload zsh/complist
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey '^[[Z' reverse-menu-complete
bindkey -M menuselect '^[' vi-cmd-mode
bindkey -M menuselect '^e' undo

setopt MENU_COMPLETE
setopt AUTO_LIST
setopt COMPLETE_IN_WORD
unsetopt AUTO_MENU

# -----------------------------------------------------------------------------
# Vi Mode & Text Objects
# -----------------------------------------------------------------------------
set -o vi
KEYTIMEOUT=1

autoload -Uz select-bracketed select-quoted
zle -N select-quoted
zle -N select-bracketed
for km in viopp visual; do
  bindkey -M $km -- '-' vi-up-line-or-history
  for c in {a,i}${(s..)^:-\'\"\`\|,./:;=+@}; do
    bindkey -M $km $c select-quoted
  done
  for c in {a,i}${(s..)^:-'()[]{}<>bB'}; do
    bindkey -M $km $c select-bracketed
  done
done

autoload -Uz surround
zle -N delete-surround surround
zle -N add-surround surround
zle -N change-surround surround
bindkey -M vicmd cs change-surround
bindkey -M vicmd ds delete-surround
bindkey -M vicmd gs add-surround
bindkey -M visual gs add-surround

_reset_cursor_color() { printf '\e]112\a' }

zle-keymap-select() {
  if [[ $KEYMAP = vicmd ]]; then
    printf '\e]12;Cyan\a'
  else
    _reset_cursor_color
  fi
}
zle -N zle-keymap-select

zle-line-init() { zle -K viins }
zle -N zle-line-init

precmd_functions+=(_reset_cursor_color)

# -----------------------------------------------------------------------------
# Keymaps
# -----------------------------------------------------------------------------
_clip_paste() {
  if (( $+commands[pbpaste] )); then
    pbpaste
  elif (( $+commands[wl-paste] )); then
    wl-paste -n
  elif (( $+commands[xclip] )); then
    xclip -o -selection clipboard
  fi
}

_clip_copy() {
  if (( $+commands[pbcopy] )); then
    pbcopy
  elif (( $+commands[wl-copy] )); then
    wl-copy
  elif (( $+commands[xclip] )); then
    xclip -i -selection clipboard
  fi
}

_paste_clipboard() {
  LBUFFER+="$(_clip_paste)"
}
zle -N _paste_clipboard
bindkey '^v' _paste_clipboard
bindkey -M vicmd '^v' _paste_clipboard

vi-yank-clipboard() {
  zle vi-yank
  printf '%s' "$CUTBUFFER" | _clip_copy
}
zle -N vi-yank-clipboard
bindkey -M vicmd 'y' vi-yank-clipboard

bindkey -s '^k' '^[k'
bindkey -s '^H' '^w'

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^e' edit-command-line

foreground() {
  BUFFER="fg"
  zle accept-line
}
zle -N foreground
if [ -z "$TMUX" ]; then
  bindkey '^z' foreground
  bindkey -M vicmd '^z' foreground
  bindkey -M viins '^z' foreground
fi

# -----------------------------------------------------------------------------
# Prompt
# -----------------------------------------------------------------------------
setopt PROMPT_SUBST
autoload -Uz vcs_info

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats '|%b'
zstyle ':vcs_info:git:*' actionformats '|%b|%a'

virtualenv_info() {
  [[ -n "${VIRTUAL_ENV:-}" ]] && echo "($(basename "$VIRTUAL_ENV"))"
}

precmd() {
  vcs_info
  PROMPT="$(virtualenv_info)%B%F{red}[%f%n@%m %F{cyan}%~%f%F{red}]%f %(?.%F{green}✔.%F{red}✘%?)%f %b${vcs_info_msg_0_}"$'\n'"%B»%b "
}
PS2='%F{green}%_>%f '

# -----------------------------------------------------------------------------
# Directory Navigation, Aliases & Tmux Helper
# -----------------------------------------------------------------------------
setopt autopushd pushdignoredups

alias \
  sz="source $HOME/.zshrc" \
  ..='cd ..' \
  ...='cd ../..' \
  ....='cd ../../..' \
  .....='cd ../../../..' \
  ......='cd ../../../../..' \
  d-='cd -' \
  1='cd +1' \
  2='cd +2' \
  3='cd +3' \
  4='cd +4' \
  5='cd +5' \
  6='cd +6' \
  7='cd +7' \
  8='cd +8' \
  9='cd +9' \
  mv='mv -v' \
  cp='cp -r -v' \
  grep='grep -i --color=auto' \
  df='df -h'

d() {
  [[ ${1:-} == "-" ]] && cd - && return
  [ -z "${1:-}" ] && dirs -v && return || cd +"$1"
}

mkd() {
  mkdir -p "$@" && echo "create $(realpath "$@")"
}

mkdc() {
  mkdir -p "$@" && echo "create $(realpath "$@")" &&
    echo "cd to $(realpath "$@")" &&
    eval cd "\"\$$#\""
}

if [[ "$OSTYPE" == "darwin"* ]]; then
  if (( $+commands[gls] )); then
    alias \
      ls='gls --group-directories-first --color=always -h' \
      ll='gls --group-directories-first --color=always -hl' \
      la='gls --group-directories-first -lah --color=always'
  else
    alias \
      ls='ls -Gh' \
      ll='ls -Ghl' \
      la='ls -Glah'
  fi
else
  alias \
    ls='ls --group-directories-first --color=always -h' \
    ll='ls --group-directories-first --color=always -hl' \
    la='ls --group-directories-first -lah --color=always'
fi

tmux() {
  if [ "$#" -gt 0 ]; then
    command tmux "$@"
    return
  fi
  command tmux new-session -s "None" 2>/dev/null || command tmux attach-session -t "None"
}

if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi
EOF

cat <<'EOF' >"$HOME/.config/direnv/direnv.toml"
[whitelist]
prefix = [
    "$HOME/projects/**/*",
]
EOF

cat <<'EOF' >"$HOME/.config/direnv/direnvrc"
# ~/.config/direnv/direnvrc

layout_gvm() {
  local version=$1
  if [[ -z "$version" ]]; then
    # Optional: Look for a .go-version file if no version is provided
    if [[ -f .go-version ]]; then
      version=$(cat .go-version)
    else
      echo "Error: no version specified for layout_gvm"
      return 1
    fi
  fi

  # Path to gvm's go installations (default location)
  local gvm_go_root="$GVM_ROOT/gos/$version"

  if [[ -d "$gvm_go_root" ]]; then
    export GOROOT="$gvm_go_root"
    PATH_add "$gvm_go_root/bin"

    # Optional: Set up a local GOPATH for the project (recommended for older projects)
    # export GOPATH="$PWD/.direnv/gopath"
    # PATH_add "$GOPATH/bin"

    echo "Using GVM: $version"
  else
    echo "Error: GVM version '$version' not found in $GVM_ROOT/gos/"
    return 1
  fi
}


layout_anaconda() {
  local name=$1
  local env_path=$(conda info --envs | grep "^$name " | awk '{print $NF}')
  if [[ -z "$env_path" ]]; then
    echo "Conda env '$name' not found."
    return 1
  fi
  export CONDA_PREFIX=$env_path
  export CONDA_DEFAULT_ENV=$name
  # THIS LINE IS CRUCIAL:
  PATH_add "$env_path/bin"
}

layout_uv() {
  if [[ -d ".venv" ]]; then
    VIRTUAL_ENV="$(pwd)/.venv"
  fi

  if [[ -z $VIRTUAL_ENV || ! -d $VIRTUAL_ENV ]]; then
    log_status "No virtual environment exists. Executing \`uv venv\` to create one."
    uv venv
    VIRTUAL_ENV="$(pwd)/.venv"
  fi

  if [ -d ".venv/bin" ]; then
    PATH_add .venv/bin
  elif [ -d ".venv/Scripts" ]; then
    PATH_add .venv/Scripts
  fi

  export VIRTUAL_ENV
}


layout_poetry() {
  PYPROJECT_TOML="${PYPROJECT_TOML:-pyproject.toml}"
  if [[ ! -f "$PYPROJECT_TOML" ]]; then
    log_status "No pyproject.toml found. Run poetry init first."
    return 1
  fi

  # Find the directory of the virtualenv
  if [[ -d ".venv" ]]; then
    VIRTUAL_ENV="$(pwd)/.venv"
  else
    VIRTUAL_ENV=$(poetry env info --path 2>/dev/null ; true)
  fi

  # If it doesn't exist, create it and install all dependencies (including dev)
  if [[ -z $VIRTUAL_ENV || ! -d $VIRTUAL_ENV ]]; then
    log_status "No virtual environment found. Running poetry install..."
    poetry install --with dev
    VIRTUAL_ENV=$(poetry env info --path)
  fi

  PATH_add "$VIRTUAL_ENV/bin"
  export POETRY_ACTIVE=1
  export VIRTUAL_ENV
}
EOF

echo "Installed ~/.tmux.conf, ~/.zshrc, and ~/.config/direnv/{direnv.toml,direnvrc}"
if [ -n "${TMUX:-}" ]; then
  tmux source-file "$HOME/.tmux.conf"
  echo "Reloaded active tmux config."
fi
