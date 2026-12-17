#!/bin/sh

# XDG base and user directory setup. Safe to source (e.g. from ~/.profile)

: "${HOME:?HOME must be set}"

# Load user-dirs overrides. set -a exports every variable the file assigns.
_user_dirs_file="${XDG_CONFIG_HOME:-${HOME}/.config}/user-dirs.dirs"
if [ -f "${_user_dirs_file}" ] && [ -r "${_user_dirs_file}" ]; then
    _user_dirs_flags="$-"
    set -a
    # shellcheck source=/dev/null
    . "${_user_dirs_file}"
    case "${_user_dirs_flags}" in
      *a*) ;;
      *) set +a ;;
    esac
fi
unset _user_dirs_file _user_dirs_flags

# Base directories
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-${HOME}/.cache}"

# User directories
export XDG_DOCUMENTS_DIR="${XDG_DOCUMENTS_DIR:-${HOME}/Documents}"
export XDG_DOWNLOAD_DIR="${XDG_DOWNLOAD_DIR:-${HOME}/Downloads}"
export XDG_MUSIC_DIR="${XDG_MUSIC_DIR:-${HOME}/Audios}"
export XDG_AUDIOS_DIR="${XDG_AUDIOS_DIR:-${XDG_MUSIC_DIR}}"
export XDG_PICTURES_DIR="${XDG_PICTURES_DIR:-${HOME}/Pictures}"
export XDG_PUBLICSHARE_DIR="${XDG_PUBLICSHARE_DIR:-${HOME}/Public}"
export XDG_TEMPLATES_DIR="${XDG_TEMPLATES_DIR:-${HOME}/Templates}"

# Create everything in a single mkdir call
command mkdir -p -- \
    "${XDG_CONFIG_HOME}" \
    "${XDG_DATA_HOME}" \
    "${XDG_STATE_HOME}" \
    "${XDG_CACHE_HOME}" \
    "${XDG_DOCUMENTS_DIR}" \
    "${XDG_DOWNLOAD_DIR}" \
    "${XDG_MUSIC_DIR}" \
    "${XDG_AUDIOS_DIR}" \
    "${XDG_PICTURES_DIR}" \
    "${XDG_PUBLICSHARE_DIR}" \
    "${XDG_TEMPLATES_DIR}"

