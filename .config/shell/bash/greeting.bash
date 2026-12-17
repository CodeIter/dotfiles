#!/usr/bin/env bash

if [[ -z "${BASHRC_SOURCED:-}" ]] ; then

  # Print motd file
  if [[ -f "${PREFIX:-}/etc/motd.sh" ]] \
  && [[ -x "${PREFIX:-}/etc/motd.sh" ]] ; then
    "${PREFIX:-}/etc/motd.sh"
  elif [[ -f "${PREFIX:-}/etc/motd" ]] \
  && [[ -r "${PREFIX:-}/etc/motd" ]] ; then
    cat "${PREFIX:-}/etc/motd" \
    | (command_exists tte && tte print || cat)
  fi
  echo

  command_exists neofetch && neofetch
  command_exists fastfetch && fastfetch

  # --sunday or --monday : start day of the week
  # Current month
  #command_exists cal  && cal --color=auto --sunday --week --one
  # Three months spanning the date
  command_exists cal  && cal --color=auto --sunday --week --three
  # Current year
  #command_exists cal  && cal --color=auto --sunday --week --year
  # Next 12 months
  #command_exists cal  && cal --color=auto --sunday --week --twelve

  for _i in \
    "${XDG_DATA_HOME:-${HOME}/.local/share}/remind/reminders.rem" \
    "${XDG_CONFIG_HOME:-${HOME}/.config}/remind/reminders.rem" \
    "${HOME}/.reminders.rem" \
    "${HOME}/.reminders"
  do
    if [[ -f "${_i}" ]] ; then
      if command_exists remind ; then
        (\
          echo -n "* Your reminders at \"~/"
          echo "$(realpath --relative-to="${HOME}" "${_i}")\""
          echo
          remind "${_i}"
          ) | (command_exists tte && tte print || cat)
        break
      fi
    fi
  done
  unset _i

  #command clear

  echo
  seq 1 "$(tput cols)" \
  | sort -R \
  | (\
    if command -v spark &> /dev/null ; then
      command spark
    else  command cat
    fi
  ) \
  | (\
    if command -v lolcat &> /dev/null ; then
      command lolcat -a
    else
      command cat
    fi
  )
  echo

  command_exists cmatrix && cmatrix

fi

export BASHRC_SOURCED=true

(\
  echo "Hello Master ${USERNAME:-${USER}}"
  echo "How can i serve you today"
  echo Ready Master $USER
) | (command_exists tte && tte waves || cat)
echo

