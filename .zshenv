#!/usr/bin/env zsh

# For non-interactive shell

[[ -o interactive ]] || return

# For interactive shell

export SHELL_RC_ROOT_DIR="${SHELL_RC_ROOT_DIR:-${XDG_CONFIG_HOME:-${HOME}/.config}/shell}"

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
