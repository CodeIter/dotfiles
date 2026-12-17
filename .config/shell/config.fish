#!/usr/bin/env fish

if status is-login

  # Commands to run in login sessions
  if test -r "$SHELL_RC_ROOT_DIR/fish/login.fish"
    source "$SHELL_RC_ROOT_DIR/fish/login.fish"
  end

else

  # Commands to run in non-login sessions
  if test -r "$SHELL_RC_ROOT_DIR/fish/nonlogin.fish"
    source "$SHELL_RC_ROOT_DIR/fish/nonlogin.fish"
  end

end

if status is-interactive

  # Commands to run in interactive sessions
  if test -r "$SHELL_RC_ROOT_DIR/fish/interactive.fish"
    source "$SHELL_RC_ROOT_DIR/fish/interactive.fish"
  end

else

  # Commands to run in non-interactive sessions
  if test -r "$SHELL_RC_ROOT_DIR/fish/noninteractive.fish"
    source "$SHELL_RC_ROOT_DIR/fish/noninteractive.fish"
  end

end

