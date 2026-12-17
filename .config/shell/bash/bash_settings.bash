#!/usr/bin/env bash

# Fail the entire pipeline if any command fails (including in pipes)
set -o pipefail

# Prevent accidental overwriting of files with redirection
set -o noclobber
set +o noclobber

# Set the editing-mode option to vi
set -o vi

# Enable extended debugging options
shopt -s extdebug

# Change directories just by typing the directory name
shopt -s autocd

# Enable recursive globbing
shopt -s globstar

# Enable extended pattern matching
shopt -s extglob

# Allow unmatched globs to expand as an empty list
#shopt -s nullglob

# Append to the history file instead of overwriting it
shopt -s histappend

# Enable history verification before executing a recalled line
shopt -s histverify

# Use clear -x directly as the Ctrl+L binding.
# It moves the prompt to the top and keeps the earlier output in scrollback, because -x stops clear from
# erasing the scrollback buffer.
bind -m vi-insert -x '"\C-l": clear -x'
bind -m vi-command -x '"\C-l": clear -x'

# Set the location of the Bash command history file to ~/.local/share/bash_history
export HISTFILE="${HOME}/.local/share/bash_history"

# set the history size
export HISTSIZE=-1
export HISTFILESIZE=-1

# ignore duplicate commands in the history
export HISTCONTROL=ignoreboth:erasedups

export HISTIGNORE="x:xx:bye:close:logout:out:exit:cls:clear:c:hist:history:h:history-stats:ls:ll:l:la:l.:echo:cd:cdh:cds:cdm:cdb:..:...:....:cd-history-stats:history-clear:pwd"

# logs out an idle interactive shell.
#TMOUT=300 # 5min

# Sets the number of directory levels to show in the prompt
export PROMPT_DIRTRIM=2

