#!/usr/bin/env bash

# function toggle_set_x
toggle_set_x() {
  if [[ $- == *x* ]] ; then
    set +x
  else
    set -x
  fi
}

