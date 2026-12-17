#!/usr/bin/env bash

# removes every occurrence of each given directory from $PATH and leaves the
# rest of the entries in their original order.
unpath() {
    if [ "$#" -eq 0 ]; then
        printf 'Usage: unpath path...\n' >&2
        return 1
    fi

    local IFS=':'
    local -a dirs kept
    local dir arg skip

    # Split $PATH on ':' and keep empty entries (an empty entry means the
    # current directory)
    read -r -a dirs <<< "$PATH:"

    for dir in "${dirs[@]}"; do
        skip=0
        for arg in "$@"; do
            if [ "$dir" = "$arg" ]; then
                skip=1
                break
            fi
        done
        if [ "$skip" -eq 0 ]; then
            kept+=("$dir")
        fi
    done

    PATH="${kept[*]}"
}

