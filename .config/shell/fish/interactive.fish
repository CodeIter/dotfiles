#!/usr/bin/env fish

# Rotate shell early
# Changing the schedule now means editing only shell_rotation. All three shells pick it up the next time they start.
# If the file is missing or unreadable, the rotation is skipped and the shell starts normally.
# Each file should have exactly seven lines, one per weekday. Blank or misspelled lines are skipped by the command -v check, so a typo means that day simply doesn't rotate.
# Weekly schedule is read from ~/.config/shell/shell_rotation (shared by config.fish, .bashrc and .zshrc)
set -l rotation_file "$SHELL_RC_ROOT_DIR/shell_rotation"
if test -r $rotation_file
    # Command substitution splits the file on newlines, giving one element per line, Monday first
    set -g ROTATION_CONFIG (cat $rotation_file)
    if status is-interactive; and not set -q SHELL_ROTATED
        set -l target $ROTATION_CONFIG[(date +%u)] # fish arrays are 1-indexed
        if test "$target" != fish; and type -q $target
            set -gx SHELL_ROTATED 1
            echo "Shell Rotation enabled! Switching to $target..."
            exec $target
        end
    end
end

if test -r "$SHELL_RC_ROOT_DIR/fish/xdg.fish"
  source "$SHELL_RC_ROOT_DIR/fish/xdg.fish"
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
