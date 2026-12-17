#!/usr/bin/env bash

setpath() {
  local arg dir status=0
  local noargs=false noexpand=false
  local have_realpath=false

  [[ -n ${NOARGS:-} ]] && noargs=true
  [[ -n ${NOEXPAND:-} ]] && noexpand=true
  command -v realpath > /dev/null 2>&1 && have_realpath=true

  for arg in "$@"; do
    if ! $noargs; then
      case $arg in
        --)
          noargs=true
          continue
          ;;
        -n | --noexpand)
          noexpand=true
          continue
          ;;
      esac
    fi

    if [[ ! -d $arg ]]; then
      printf 'Error: %s: no such directory: %s\n' "${FUNCNAME[0]}" "$arg" >&2
      status=1
      continue
    fi

    dir=$arg
    if ! $noexpand && $have_realpath; then
      # The `-s` option in `realpath -se` means "strip" and does not follow
      # symlinks, so the path is made absolute and normalized, but symlinks
      # are kept. If you want symlinks resolved, use `realpath -e` instead.
      dir=$(realpath -e -- "$arg" 2> /dev/null) || dir=$arg
    fi

    case ":${PATH}:" in
      *":${dir}:"*) continue ;;
    esac

    if [[ -n $PATH ]]; then
      PATH+=":${dir}"
    else
      PATH=$dir
    fi
    export PATH
  done

  return "$status"
}

