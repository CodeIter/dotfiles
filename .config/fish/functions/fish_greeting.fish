#!/usr/bin/env fish

function fish_greeting
    if type -q fastfetch
        fastfetch
    else
        echo "Welcome to fish"
    end
    echo
    set -g SHELL_WELCOME "Welcome master $USER"
end

