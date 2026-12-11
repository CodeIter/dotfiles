
# Rotate shell early
# Weekly schedule: Mon Tue Wed Thu Fri Sat Sun
# ROTATION_CONFIG must be identical in config.fish, .bashrc and .zshrc
set -g ROTATION_CONFIG fish zsh bash fish zsh bash fish
if status is-interactive; and not set -q SHELL_ROTATED
    set -l target $ROTATION_CONFIG[(date +%u)] # fish arrays are 1-indexed
    if test "$target" != fish; and type -q $target
        set -gx SHELL_ROTATED 1
        echo "Shell Rotation enabled! Switching to $target..."
        exec $target
    end
end

test -f ~/.config/fish/local.fish; and source ~/.config/fish/local.fish

# SSH Agent (interactive shells only, requires SSH_KEY from local.fish)
# Put in ~/.config/fish/local.fish a path to your ssh key : set -gx SSH_KEY ~/.ssh/id_XXXXXX
if status is-interactive; and test -n "$SSH_KEY"
    if test -z "$SSH_AUTH_SOCK"
        eval (ssh-agent -c) > /dev/null
    end
    ssh-add -l > /dev/null 2>&1
    or ssh-add $SSH_KEY 2>/dev/null
end

if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# overwrite greeting
function fish_greeting
  fastfetch
  echo Ready Master $USER
end

if test -f /usr/share/doc/pkgfile/command-not-found.fish
  source /usr/share/doc/pkgfile/command-not-found.fish
end

set -gx PATH ~/Projects/shellscript.git/bin $PATH
set -gx PATH ~/.local/bin $PATH
set -gx PATH $PATH ~/.local/share/gem/ruby/3.4.0/bin
set -gx PATH $PATH ~/go/bin
set -gx PATH $PATH /opt/flutter/bin

set -gx NVM_DIR ~/.nvm
bass source ~/.nvm/nvm.sh --no-use
nvm use default --silent

if test -z "$EDITOR"
    for e in nvim vim micro nano vi
        if command -q $e
            set -gx EDITOR $e
            break
        end
    end
end
