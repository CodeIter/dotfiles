#!/usr/bin/env bash

# ask PROMPT [DEFAULT]
#   DEFAULT: optional "y" or "n", used when the user presses Enter.
# Returns 0 for yes, 1 for no, 1 on end of input, 2 on invalid DEFAULT.
ask() {
    local prompt=${1:-Continue?}
    local default=${2,,}
    local hint response answer

    case $default in
        y) hint='[Y/n]' ;;
        n) hint='[y/N]' ;;
        '') hint='[y/n]' ;;
        *)
            printf 'ask: DEFAULT must be "y" or "n", got: %s\n' "$2" >&2
            return 2
            ;;
    esac

    while true; do
        if ! read -r -p "${prompt} ${hint} " response; then
            printf '\n' >&2
            return 1
        fi

        # Lowercase and strip all whitespace
        answer=${response,,}
        answer=${answer//[[:space:]]/}

        if [[ -z $answer ]]; then
            if [[ -z $default ]]; then
                printf 'Please answer y or n.\n' >&2
                continue
            fi
            answer=$default
        fi

        case $answer in
            y|yes) return 0 ;;
            n|no)  return 1 ;;
            *)     printf 'Invalid response: %s\n' "$response" >&2 ;;
        esac
    done
}

