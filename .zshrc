
# Rotate shell early
# Weekly schedule: Mon Tue Wed Thu Fri Sat Sun
# ROTATION_CONFIG must be identical in config.fish, .bashrc and .zshrc
ROTATION_CONFIG=(fish zsh bash fish zsh bash fish)
if [[ -o interactive ]] && [[ -z "${SHELL_ROTATED:-}" ]]; then
    target=${ROTATION_CONFIG[$(date +%u)]} # zsh arrays are 1-indexed, like fish
    if [[ "$target" != zsh ]] && command -v "$target" >/dev/null; then
        export SHELL_ROTATED=1
        echo "Shell Rotation enabled! Switching to $target..."
        exec "$target"
    fi
fi

[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# SSH Agent (requires SSH_KEY from .zshrc.local)
# Put in ~/.zshrc.local a path to your ssh key : export SSH_KEY="$HOME/.ssh/id_XXXXXX"
if [ -n "$SSH_KEY" ]; then
  if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s)" > /dev/null
  fi
  ssh-add -l > /dev/null 2>&1 || ssh-add "$SSH_KEY" 2>/dev/null
fi

echo Ready Master $USER

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

if [[ -f /usr/share/cachyos-zsh-config/cachyos-config.zsh ]] ; then
  source /usr/share/cachyos-zsh-config/cachyos-config.zsh
fi

if [[ -f /usr/share/doc/pkgfile/command-not-found.zsh ]]; then
  source /usr/share/doc/pkgfile/command-not-found.zsh
fi

export PATH=~/Projects/shellscript.git/bin:$PATH
export PATH=~/.local/bin:$PATH
export PATH=$PATH:~/.local/share/gem/ruby/3.4.0/bin
export PATH=$PATH:~/go/bin
export PATH=$PATH:/opt/flutter/bin

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm

# Custom ZLE widgets
# prefix the command with sudo
sudo-prefix() {
  BUFFER="sudo $BUFFER"
  CURSOR=$#BUFFER
}
zle -N sudo-prefix
bindkey '\es' sudo-prefix   # Alt-s

# Custom ZLE widgets
# insert the current date
insert-date() {
  LBUFFER+="$(date +%F)"
}
zle -N insert-date
bindkey '^Xd' insert-date   # Ctrl-X then d
