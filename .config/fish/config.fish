#!/usr/bin/env fish

if test -z "$SHELL_RC_ROOT_DIR"
    if test -n "$XDG_CONFIG_HOME"
        set -gx SHELL_RC_ROOT_DIR "$XDG_CONFIG_HOME/shell"
    else
        set -gx SHELL_RC_ROOT_DIR "$HOME/.config/shell"
    end
end

if test -r "$SHELL_RC_ROOT_DIR/config.fish"
    source "$SHELL_RC_ROOT_DIR/config.fish"
end

