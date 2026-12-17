#!/usr/bin/env bash

# ~/.bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# The announcement for CVE-2022-24765 recommends setting
# GIT_CEILING_DIRECTORIES to prevent out-of-bounds config
# access.
export GIT_CEILING_DIRECTORIES="${HOME}"

export PASSWORD_STORE="${HOME}/.password-store"

export SHELL_RC_ROOT_DIR="${SHELL_RC_ROOT_DIR:-${XDG_CONFIG_HOME:-${HOME}/.config}/shell}"
source "${SHELL_RC_ROOT_DIR}/bashrc"

if [[ -f "$HOME/.asdf/asdf.sh" ]] ; then
  source "$HOME/.asdf/asdf.sh"
fi
if [[ -f "$HOME/.asdf/completions/asdf.bash" ]] ; then
  source "$HOME/.asdf/completions/asdf.bash"
fi
