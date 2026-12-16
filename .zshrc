
mkdir -p ~/.config/shell

# Rotate shell early
# Changing the schedule now means editing only shell_rotation. All three shells pick it up the next time they start.
# If the file is missing or unreadable, the rotation is skipped and the shell starts normally.
# Each file should have exactly seven lines, one per weekday. Blank or misspelled lines are skipped by the command -v check, so a typo means that day simply doesn't rotate.
# Weekly schedule is read from ~/.config/shell/shell_rotation (shared by config.fish, .bashrc and .zshrc)
ROTATION_FILE="$HOME/.config/shell/shell_rotation"
if [[ -r "$ROTATION_FILE" ]]; then
    # ${(@f)...} splits the file contents on newlines, one element per line, Monday first
    ROTATION_CONFIG=("${(@f)$(<"$ROTATION_FILE")}")
    if [[ -o interactive ]] && [[ -z "${SHELL_ROTATED:-}" ]]; then
        target=${ROTATION_CONFIG[$(date +%u)]} # zsh arrays are 1-indexed, like fish
        if [[ "$target" != zsh ]] && command -v "$target" >/dev/null; then
            export SHELL_ROTATED=1
            echo "Shell Rotation enabled! Switching to $target..."
            exec "$target"
        fi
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

if [[ -z $EDITOR ]]; then
  for e in nvim vim micro nano vi; do
    (( $+commands[$e] )) && { export EDITOR=$e; break; }
  done
fi

# Custom ZLE widgets

# Toggle sudo on the current command
toggle-sudo() {
  if [[ $BUFFER == sudo\ * ]]; then
    BUFFER=${BUFFER#sudo }
  else
    BUFFER="sudo $BUFFER"
  fi
  CURSOR=$#BUFFER
}
zle -N toggle-sudo
bindkey '\es' toggle-sudo # Alt-s

# Go up one directory without typing
cd-up() {
  builtin cd ..
  # prompt is computed in a precmd hook like Powerlevel10k and Starship
  local f ; for f in $precmd_functions; do $f; done
  zle reset-prompt
  zle -R # forces a redraw of the current line
}
zle -N cd-up
bindkey '\eu' cd-up # Alt-u

# Go to the previous directory without typing
cd-previous() {
  builtin cd - >/dev/null || return
  # prompt is computed in a precmd hook like Powerlevel10k and Starship
  local f ; for f in $precmd_functions; do $f; done
  zle reset-prompt
  zle -R # forces a redraw of the current line
}
zle -N cd-previous
bindkey '\ep' cd-previous # Alt-p

# Change to the root of the current git repository
cd-git-root() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || {
    zle -M "Not inside a git repository"
    return 1
  }
  builtin cd -- "$root"
  # prompt is computed in a precmd hook like Powerlevel10k and Starship
  local f ; for f in $precmd_functions; do $f; done
  zle reset-prompt
  zle -R
}
zle -N cd-git-root
bindkey '^Xg' cd-git-root # Ctrl-x g

# Edit the current command in your editor
# Depend on EDITOR variable.
export EDITOR="${EDITOR:-nano}"
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '\ee' edit-command-line # Alt-E

# Incrment crrent arg nmber at prompt
autoload -Uz incarg
zle -N incarg
bindkey '^\e+' incarg # Alt +

# Copy the command line to the clipboard
copy-buffer() {
  local cmd
  if [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-copy] )); then
    cmd=(wl-copy)
  elif [[ -n $DISPLAY ]] && (( $+commands[xclip] )); then
    cmd=(xclip -selection clipboard)
  elif [[ -n $DISPLAY ]] && (( $+commands[xsel] )); then
    cmd=(xsel --clipboard --input)
  else
    zle -M "No clipboard tool found (install wl-clipboard, xclip, or xsel)"
    return 1
  fi
  print -rn -- "$BUFFER" | "${cmd[@]}"
  zle -M "Copied to clipboard"
}
zle -N copy-buffer
bindkey '^Xy' copy-buffer # Ctrl-x y

# Insert the current directory, quoted if needed
insert-pwd() {
  LBUFFER+=${(q)PWD}
}
zle -N insert-pwd
bindkey '^Xp' insert-pwd # Ctrl-x p

# Strip leading and trailing whitespace from the buffer
trim-buffer() {
  BUFFER=${${BUFFER##[[:space:]]#}%%[[:space:]]#}
  CURSOR=$#BUFFER
}
zle -N trim-buffer
bindkey '^Xt' trim-buffer # Ctrl-x t

# Insert a random UUID at the cursor
insert-uuid() {
  local id
  id=$(uuidgen 2>/dev/null || cat /proc/sys/kernel/random/uuid 2>/dev/null)
  LBUFFER+=$id
}
zle -N insert-uuid
bindkey '^Xu' insert-uuid # Ctrl-x u
