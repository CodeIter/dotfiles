#!/usr/bin/env bash

_upm_usage() {
  cat >&2 <<'EOF'
Usage:
  upm install packages...
  upm update
  upm upgrade
  upm search term_search
  upm show package_name
EOF
}

# Print the name of the first supported package manager found
_upm_detect() {
  if [[ -n "${TERMUX_VERSION-}" ]] && command -v pkg &>/dev/null; then echo termux
  elif command -v nala &>/dev/null; then echo nala
  elif command -v aptitude &>/dev/null; then echo aptitude
  elif command -v apt &>/dev/null; then echo apt
  elif command -v apt-get &>/dev/null; then echo apt-get
  elif command -v dnf &>/dev/null; then echo dnf
  elif command -v yum &>/dev/null; then echo yum
  elif command -v zypper &>/dev/null; then echo zypper
  elif command -v pacman &>/dev/null; then echo pacman
  elif command -v apk &>/dev/null; then echo apk
  elif command -v xbps-install &>/dev/null; then echo xbps
  elif command -v emerge &>/dev/null; then echo emerge
  elif command -v eopkg &>/dev/null; then echo eopkg
  elif command -v slackpkg &>/dev/null; then echo slackpkg
  else return 1
  fi
}

# Build the command for a backend and action into the global array UPM_CMD
_upm_build() {
  local backend=$1 action=$2
  shift 2
  UPM_CMD=()
  case "$backend:$action" in
    termux:install)   UPM_CMD=(pkg install "$@") ;;
    termux:update)    UPM_CMD=(pkg update) ;;
    termux:upgrade)   UPM_CMD=(pkg upgrade) ;;
    termux:search)    UPM_CMD=(pkg search "$@") ;;
    termux:show)      UPM_CMD=(pkg show "$@") ;;

    nala:install)     UPM_CMD=(nala install "$@") ;;
    nala:update)      UPM_CMD=(nala update) ;;
    nala:upgrade)     UPM_CMD=(nala upgrade) ;;
    nala:search)      UPM_CMD=(nala search "$@") ;;
    nala:show)        UPM_CMD=(nala show "$@") ;;

    aptitude:install) UPM_CMD=(aptitude install "$@") ;;
    aptitude:update)  UPM_CMD=(aptitude update) ;;
    aptitude:upgrade) UPM_CMD=(aptitude safe-upgrade) ;;
    aptitude:search)  UPM_CMD=(aptitude search "$@") ;;
    aptitude:show)    UPM_CMD=(aptitude show "$@") ;;

    apt:install)      UPM_CMD=(apt install "$@") ;;
    apt:update)       UPM_CMD=(apt update) ;;
    apt:upgrade)      UPM_CMD=(apt upgrade) ;;
    apt:search)       UPM_CMD=(apt search "$@") ;;
    apt:show)         UPM_CMD=(apt show "$@") ;;

    apt-get:install)  UPM_CMD=(apt-get install "$@") ;;
    apt-get:update)   UPM_CMD=(apt-get update) ;;
    apt-get:upgrade)  UPM_CMD=(apt-get upgrade) ;;
    apt-get:search)   UPM_CMD=(apt-cache search "$@") ;;
    apt-get:show)     UPM_CMD=(apt-cache show "$@") ;;

    dnf:install)      UPM_CMD=(dnf install "$@") ;;
    dnf:update)       UPM_CMD=(dnf makecache) ;;
    dnf:upgrade)      UPM_CMD=(dnf upgrade) ;;
    dnf:search)       UPM_CMD=(dnf search "$@") ;;
    dnf:show)         UPM_CMD=(dnf info "$@") ;;

    yum:install)      UPM_CMD=(yum install "$@") ;;
    yum:update)       UPM_CMD=(yum makecache) ;;
    yum:upgrade)      UPM_CMD=(yum update) ;;
    yum:search)       UPM_CMD=(yum search "$@") ;;
    yum:show)         UPM_CMD=(yum info "$@") ;;

    zypper:install)   UPM_CMD=(zypper install "$@") ;;
    zypper:update)    UPM_CMD=(zypper refresh) ;;
    zypper:upgrade)   UPM_CMD=(zypper update) ;;
    zypper:search)    UPM_CMD=(zypper search "$@") ;;
    zypper:show)      UPM_CMD=(zypper info "$@") ;;

    pacman:install)   UPM_CMD=(pacman -S "$@") ;;
    pacman:update)    UPM_CMD=(pacman -Sy) ;;
    pacman:upgrade)   UPM_CMD=(pacman -Syu) ;;
    pacman:search)    UPM_CMD=(pacman -Ss "$@") ;;
    pacman:show)      UPM_CMD=(pacman -Si "$@") ;;

    apk:install)      UPM_CMD=(apk add "$@") ;;
    apk:update)       UPM_CMD=(apk update) ;;
    apk:upgrade)      UPM_CMD=(apk upgrade) ;;
    apk:search)       UPM_CMD=(apk search "$@") ;;
    apk:show)         UPM_CMD=(apk info -a "$@") ;;

    xbps:install)     UPM_CMD=(xbps-install -S "$@") ;;
    xbps:update)      UPM_CMD=(xbps-install -S) ;;
    xbps:upgrade)     UPM_CMD=(xbps-install -Su) ;;
    xbps:search)      UPM_CMD=(xbps-query -Rs "$@") ;;
    xbps:show)        UPM_CMD=(xbps-query -R "$@") ;;

    emerge:install)   UPM_CMD=(emerge "$@") ;;
    emerge:update)    UPM_CMD=(emerge --sync) ;;
    emerge:upgrade)   UPM_CMD=(emerge -uDN @world) ;;
    emerge:search)    UPM_CMD=(emerge --search "$@") ;;
    emerge:show)      UPM_CMD=(emerge --pretend --verbose "$@") ;;

    eopkg:install)    UPM_CMD=(eopkg install "$@") ;;
    eopkg:update)     UPM_CMD=(eopkg update-repo) ;;
    eopkg:upgrade)    UPM_CMD=(eopkg upgrade) ;;
    eopkg:search)     UPM_CMD=(eopkg search "$@") ;;
    eopkg:show)       UPM_CMD=(eopkg info "$@") ;;

    slackpkg:install) UPM_CMD=(slackpkg install "$@") ;;
    slackpkg:update)  UPM_CMD=(slackpkg update) ;;
    slackpkg:upgrade) UPM_CMD=(slackpkg upgrade-all) ;;
    slackpkg:search)  UPM_CMD=(slackpkg search "$@") ;;

    *) return 1 ;;
  esac
}

# Run a command, prefixing sudo when privileges are needed, and print the command line first
_upm_run() {
  local priv=$1
  shift
  local -a cmd=("$@")

  if (( priv )) && (( EUID != 0 )); then
    if command -v sudo &>/dev/null; then
      cmd=(sudo "${cmd[@]}")
    else
      >&2 echo "Error: root privileges required, but 'sudo' is not installed."
      return 1
    fi
  fi

  local quoted
  printf -v quoted '%q ' "${cmd[@]}"
  >&2 printf '+ %s\n' "${quoted% }"
  "${cmd[@]}"
}

upm() {
  local action=${1-}
  if [[ $# -gt 0 ]]; then shift; fi

  case "$action" in
    install|search|show)
      if [[ $# -eq 0 ]]; then _upm_usage; return 1; fi
      ;;
    update|upgrade)
      if [[ $# -gt 0 ]]; then _upm_usage; return 1; fi
      ;;
    *)
      _upm_usage
      return 1
      ;;
  esac

  local backend
  backend=$(_upm_detect) || { >&2 echo "Error: No supported package manager found."; return 1; }

  # Only installing and updating need root; Termux's pkg never does, and searches and lookups don't
  local priv=1
  if [[ $backend == termux || $action == search || $action == show ]]; then
    priv=0
  fi

  if ! _upm_build "$backend" "$action" "$@"; then
    >&2 echo "Error: '$action' is not supported by $backend."
    return 1
  fi

  _upm_run "$priv" "${UPM_CMD[@]}"
}

