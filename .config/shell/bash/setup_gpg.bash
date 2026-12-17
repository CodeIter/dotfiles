#!/usr/bin/env bash

# Setup GnuPG agent
# Set GPG_TTY needed by tmux
# See https://bbs.archlinux.org/viewtopic.php?id=262296
GPG_TTY="$(tty)"
export GPG_TTY

