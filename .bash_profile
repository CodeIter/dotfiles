#!/usr/bin/env bash

#
# ~/.bash_profile
#

if [[ -f "${HOME}/.profile" ]] \
&& [[ -r "${HOME}/.profile" ]] \
&& [[ -x "${HOME}/.profile" ]] \
; then
  source "${HOME}/.profile"
fi

[[ -f ~/.bashrc ]] && . ~/.bashrc
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
