#!/usr/bin/env bash

# command_exists COMMAND [COMMAND...]
# Returns 0 if every command is available, 1 if any is missing,
# and 2 if no commands were given. Produces no output.
command_exists() {
  if (( $# == 0 )); then
    return 2
  fi

  local _cmd
  for _cmd in "$@"; do
    command -v "${_cmd}" >/dev/null 2>&1 || return 1
  done
  return 0
}

