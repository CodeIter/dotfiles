#!/usr/bin/env fish

# XDG base and user directory setup. Safe to source (e.g. from config.fish
# or from ~/.config/fish/conf.d/xdg.fish)

# Fail early if HOME is unset or empty
if test -z "$HOME"
    echo "HOME must be set" >&2
    return 1
end

# Load user-dirs overrides. Fish has no `set -a`, so each XDG_*= line is parsed and exported manually.
set -l _user_dirs_file (test -n "$XDG_CONFIG_HOME"; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)/user-dirs.dirs
if test -f $_user_dirs_file; and test -r $_user_dirs_file
    for line in (cat -- $_user_dirs_file)
        set -l m (string match -r '^\s*(XDG_[A-Z_]+)="?([^"]*)"?\s*$' -- $line)
        test (count $m) -eq 3; or continue
        set -l value (string replace -a '${HOME}' $HOME -- $m[3] | string replace -a '$HOME' $HOME)
        set -gx $m[2] $value
    end
end

# Helper: export a variable only if it is unset or empty (matches the ${VAR:-default} behaviour)
function __xdg_default -a name fallback
    if test -z "$$name"
        set -gx $name $fallback
    end
end

# Base directories
__xdg_default XDG_CONFIG_HOME $HOME/.config
__xdg_default XDG_DATA_HOME $HOME/.local/share
__xdg_default XDG_STATE_HOME $HOME/.local/state
__xdg_default XDG_CACHE_HOME $HOME/.cache

# User directories
__xdg_default XDG_DOCUMENTS_DIR $HOME/Documents
__xdg_default XDG_DOWNLOAD_DIR $HOME/Downloads
__xdg_default XDG_MUSIC_DIR $HOME/Audios
__xdg_default XDG_AUDIOS_DIR $XDG_MUSIC_DIR
__xdg_default XDG_PICTURES_DIR $HOME/Pictures
__xdg_default XDG_PUBLICSHARE_DIR $HOME/Public
__xdg_default XDG_TEMPLATES_DIR $HOME/Templates

functions -e __xdg_default

# Create everything in a single mkdir call
command mkdir -p -- \
    "$XDG_CONFIG_HOME" \
    "$XDG_DATA_HOME" \
    "$XDG_STATE_HOME" \
    "$XDG_CACHE_HOME" \
    "$XDG_DOCUMENTS_DIR" \
    "$XDG_DOWNLOAD_DIR" \
    "$XDG_MUSIC_DIR" \
    "$XDG_AUDIOS_DIR" \
    "$XDG_PICTURES_DIR" \
    "$XDG_PUBLICSHARE_DIR" \
    "$XDG_TEMPLATES_DIR"

