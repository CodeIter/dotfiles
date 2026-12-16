#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

mkdir -p ~/.config/shell

# Rotate shell early
# Changing the schedule now means editing only shell_rotation. All three shells pick it up the next time they start.
# If the file is missing or unreadable, the rotation is skipped and the shell starts normally.
# Each file should have exactly seven lines, one per weekday. Blank or misspelled lines are skipped by the command -v check, so a typo means that day simply doesn't rotate.
# Weekly schedule is read from ~/.config/shell/shell_rotation (shared by config.fish, .bashrc and .zshrc)
ROTATION_FILE="$HOME/.config/shell/shell_rotation"
if [[ -r "$ROTATION_FILE" ]]; then
    # Read one shell name per line, Monday first.
    # Uses a while loop instead of mapfile so it also works on bash 3.2 (the default on macOS).
    ROTATION_CONFIG=()
    while IFS= read -r line; do
        ROTATION_CONFIG+=("$line")
    done < "$ROTATION_FILE"
    if [[ $- == *i* ]] && [[ -z "${SHELL_ROTATED:-}" ]]; then
        target=${ROTATION_CONFIG[$(( $(date +%u) - 1 ))]} # bash arrays are 0-indexed
        if [[ "$target" != bash ]] && command -v "$target" >/dev/null; then
            export SHELL_ROTATED=1
            echo "Shell Rotation enabled! Switching to $target..."
            exec "$target"
        fi
    fi
fi

[ -f ~/.bashrc.local ] && source ~/.bashrc.local

# SSH Agent (requires SSH_KEY from .bashrc.local)
# Put in ~/.bashrc.local a path to your ssh key : export SSH_KEY="$HOME/.ssh/id_XXXXXX"
if [ -n "$SSH_KEY" ]; then
  if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s)" > /dev/null
  fi
  ssh-add -l > /dev/null 2>&1 || ssh-add "$SSH_KEY" 2>/dev/null
fi

if [[ -f /usr/share/doc/pkgfile/command-not-found.bash ]]; then
  source /usr/share/doc/pkgfile/command-not-found.bash
fi

alias ls='ls --color=auto'
alias grep='grep --color=auto'

PS1='\n$? [ \u@\h \w ] \d \t\n\s \V jobs=\j term=\l \#/\! \W $(git branch --show-current 2>/dev/null) \a\$ '
# ---- Color variables (underscore prefix) ----
if [[ -t 1 && "${TERM:-dumb}" != dumb ]] && [[ "$(tput colors 2>/dev/null)" -ge 8 ]] 2>/dev/null; then
  _RESET='\[\e[0m\]'
  _YELLOW='\[\e[33m\]'
  _RED='\[\e[31m\]'
  _BOLD_RED='\[\e[1;31m\]'
  _BOLD_GREEN='\[\e[1;32m\]'
  _BOLD_BLUE='\[\e[1;34m\]'
  if [[ "$(tput colors)" -ge 256 ]]; then
    _PINK='\[\e[38;5;213m\]'   # pink (256-color)
  else
    _PINK='\[\e[95m\]'         # bright magenta fallback
  fi
else
  _RESET='' _YELLOW='' _RED='' _BOLD_RED='' _BOLD_GREEN='' _BOLD_BLUE='' _PINK=''
fi
# ---- Prompt ----
PS1='\n'"${_YELLOW}"'$?'"${_RESET}"' [ '"${_BOLD_GREEN}"'\u@\h'"${_RESET}"' '"${_BOLD_BLUE}"'\w'"${_RESET}"' ] '"${_YELLOW}"'\d \t'"${_RESET}"'\n'"${_BOLD_RED}"'\s \V'"${_RESET}"' '"${_PINK}"'jobs=\j term=\l cmd=\#/\!'"${_RESET}"' '"${_BOLD_BLUE}"'\W $(git branch --show-current 2>/dev/null)'"${_RESET}"' '"${_BOLD_GREEN}"'\$'"${_RESET}"' '

export PATH=~/Projects/shellscript.git/bin:$PATH
export PATH=~/.local/bin:$PATH
export PATH=$PATH:~/.local/share/gem/ruby/3.4.0/bin
export PATH=$PATH:~/go/bin
export PATH=$PATH:/opt/flutter/bin

. "$HOME/.cargo/env"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm

if [[ -z $EDITOR ]]; then
  for e in nvim vim micro nano vi; do
    if command -v "$e" >/dev/null 2>&1; then
      export EDITOR=$e
      break
    fi
  done
fi

echo Ready Master $USER
