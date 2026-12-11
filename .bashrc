#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Rotate shell early
# Weekly schedule: Mon Tue Wed Thu Fri Sat Sun
# ROTATION_CONFIG must be identical in config.fish, .bashrc and .zshrc
ROTATION_CONFIG=(fish zsh bash fish zsh bash fish)
if [[ $- == *i* ]] && [[ -z "${SHELL_ROTATED:-}" ]]; then
    target=${ROTATION_CONFIG[$(( $(date +%u) - 1 ))]} # bash arrays are 0-indexed
    if [[ "$target" != bash ]] && command -v "$target" >/dev/null; then
        export SHELL_ROTATED=1
        echo "Shell Rotation enabled! Switching to $target..."
        exec "$target"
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
PS1='[\u@\h \W]\$ '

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
