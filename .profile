#!/usr/bin/env sh

export SHELL_RC_ROOT_DIR="${SHELL_RC_ROOT_DIR:-${XDG_CONFIG_HOME:-${HOME}/.config}/shell}"

export ENV="${SHELL_RC_ROOT_DIR}/shrc"

. "${SHELL_RC_ROOT_DIR}/sh/xdg.sh"

export GPG_TTY=$(tty)

if printf '%s' "${PREFIX:-$(pwd)}" |
     command grep -qE '^(/storage/emulated/[0-9]+|/data/data/com\.termux[^/]*/files)/?.*$'
then

  if [ -f "${HOME}/.profiletermux" ] \
  && [ -r "${HOME}/.profiletermux" ] \
  && [ -x "${HOME}/.profiletermux" ] \
  ; then
    . "${HOME}/.profiletermux"
  fi

fi

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
