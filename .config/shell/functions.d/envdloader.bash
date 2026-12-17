#!/usr/bin/env bash

# envdloader.bash - load environment definitions from an env.d directory.
#
# Directory (first match wins):
#   1. argument to envdloader
#   2. ${SHELL_RC_ROOT_DIR}/env.d
#   3. ${XDG_CONFIG_HOME:-$HOME/.config}/shell/env.d
#
# Files processed (alphabetical order, so prefix with 00-, 10-, ...):
#   *.bash       sourced
#   *.bash.gpg   decrypted with gpg, then sourced
#   *.<other>    parsed as a text file, one definition per line:
#
#       # comment
#       NAME value                    export NAME="value"
#       NAME=value                    same
#       NAME "quoted $OTHER value"    double quotes: expand $VAR / ${VAR}
#       NAME 'literal $text'          single quotes: no expansion
#       NAME as list a "b c" $HOME    global indexed array  (alias: "as array")
#       NAME as assoc k=v "k 2"="v 2" global associative array (alias: "as associative")
#
#   Use \$ to get a literal dollar sign. Values are never passed to eval.
#
# Options (environment variables):
#   ENVD_REQUIRE_EXEC=1   only load files with the executable bit set (default: 1,
#                         use 0 to load every readable file)
#
# Notes:
#   * Arrays cannot be exported by bash, so list/assoc are global but not exported.
#   * *.bash files are sourced inside a function: use `declare -g` (not plain
#     `declare`) there, or the variable becomes local and disappears.
#   * Requires bash >= 4.3.

if (( BASH_VERSINFO[0] < 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 3) )); then
  printf 'envdloader: bash >= 4.3 required (found %s)\n' "${BASH_VERSION}" >&2
  return 1 2>/dev/null || exit 1
fi

_envd_warn() { printf 'envdloader: %s\n' "$*" >&2; }

# Expand $VAR, ${VAR} and \$ in a string. Single pass, no subshell, no eval.
# Values are not re-scanned, so self-referencing variables cannot loop forever.
# Result is returned in REPLY.
_envd_expand() {
  local __s=$1 __out='' __pre __tok __name __len
  local __id='[A-Za-z_][A-Za-z0-9_]*'
  local __re='^([^\\$]*)(\\\$|\$\{('"${__id}"')\}|\$('"${__id}"')|[\\$])'
  while [[ -n ${__s} ]]; do
    if [[ ${__s} =~ ${__re} ]]; then
      __pre=${BASH_REMATCH[1]}
      __tok=${BASH_REMATCH[2]}
      __name=${BASH_REMATCH[3]:-${BASH_REMATCH[4]}}
      __len=${#BASH_REMATCH[0]}
      if [[ ${__tok} == '\$' ]]; then
        __out+="${__pre}\$"
      elif [[ -n ${__name} ]]; then
        __out+="${__pre}${!__name-}"
      else
        __out+="${__pre}${__tok}"   # lone "\" or "$"
      fi
      __s=${__s:__len}
    else
      __out+=${__s}
      break
    fi
  done
  REPLY=${__out}
}

# Split a string into shell-like words (handles '...', "..." and $VAR expansion)
# into the array named by $1. Adjacent quoted/unquoted pieces are joined, so
# key="a b" becomes the single word  key=a b.
_envd_words() {
  local -n __arr=$1
  local __s=$2 __cur='' __have=0 __len __in
  local __re_ws='^[[:blank:]]+'
  local __re_sq="^'([^']*)'"
  local __re_dq='^"(([^"\\]|\\.)*)"'
  local __re_bare="^[^[:blank:]'\"]+"
  __arr=()
  while [[ -n ${__s} ]]; do
    if [[ ${__s} =~ ${__re_ws} ]]; then
      __len=${#BASH_REMATCH[0]}
      if (( __have )); then __arr+=("${__cur}"); __cur=''; __have=0; fi
    elif [[ ${__s} =~ ${__re_sq} ]]; then
      __len=${#BASH_REMATCH[0]}
      __cur+=${BASH_REMATCH[1]}; __have=1
    elif [[ ${__s} =~ ${__re_dq} ]]; then
      __len=${#BASH_REMATCH[0]}
      __in=${BASH_REMATCH[1]}
      __in=${__in//\\\"/\"}
      _envd_expand "${__in}"; __cur+=${REPLY}; __have=1
    elif [[ ${__s} =~ ${__re_bare} ]]; then
      __len=${#BASH_REMATCH[0]}
      __in=${BASH_REMATCH[0]}
      _envd_expand "${__in}"; __cur+=${REPLY}; __have=1
    else
      _envd_warn "unterminated quote near: ${__s}"
      return 1
    fi
    __s=${__s:__len}
  done
  if (( __have )); then __arr+=("${__cur}"); fi
  return 0
}

# Parse one (already trimmed, non-comment) line. $2 = context for messages.
_envd_parse_line() {
  local __line=$1 __ctx=$2 __name __val __in __i
  local -a __w
  local __id='[A-Za-z_][A-Za-z0-9_]*'
  local __re_list="^(${__id})[[:blank:]]+as[[:blank:]]+(list|array)([[:blank:]]+(.*))?\$"
  local __re_assoc="^(${__id})[[:blank:]]+as[[:blank:]]+(assoc|associative)([[:blank:]]+(.*))?\$"
  local __re_kv="^(${__id})([[:blank:]]*=[[:blank:]]*|[[:blank:]]+)(.*)\$"
  local __re_sq_full="^'([^']*)'\$"
  local __re_dq_full='^"(([^"\\]|\\.)*)"$'

  if [[ ${__line} =~ ${__re_list} ]]; then
    __name=${BASH_REMATCH[1]}; __val=${BASH_REMATCH[4]}
    [[ ${__name} == __* ]] && { _envd_warn "${__ctx}: reserved name '${__name}'"; return 1; }
    _envd_words __w "${__val}" || { _envd_warn "${__ctx}: bad list"; return 1; }
    unset -v "${__name}" 2>/dev/null
    declare -ga "${__name}" || return 1
    local -n __ref=${__name}
    __ref=("${__w[@]}")

  elif [[ ${__line} =~ ${__re_assoc} ]]; then
    __name=${BASH_REMATCH[1]}; __val=${BASH_REMATCH[4]}
    [[ ${__name} == __* ]] && { _envd_warn "${__ctx}: reserved name '${__name}'"; return 1; }
    _envd_words __w "${__val}" || { _envd_warn "${__ctx}: bad assoc"; return 1; }
    unset -v "${__name}" 2>/dev/null
    declare -gA "${__name}" || return 1
    local -n __ref=${__name}
    for __i in "${__w[@]}"; do
      if [[ ${__i} == ?*=* ]]; then
        __ref["${__i%%=*}"]=${__i#*=}
      else
        _envd_warn "${__ctx}: expected key=value, got '${__i}'"
      fi
    done

  elif [[ ${__line} =~ ${__re_kv} ]]; then
    __name=${BASH_REMATCH[1]}; __val=${BASH_REMATCH[3]}
    [[ ${__name} == __* ]] && { _envd_warn "${__ctx}: reserved name '${__name}'"; return 1; }
    if [[ ${__val} =~ ${__re_sq_full} ]]; then
      __val=${BASH_REMATCH[1]}
    elif [[ ${__val} =~ ${__re_dq_full} ]]; then
      __in=${BASH_REMATCH[1]}
      __in=${__in//\\\"/\"}
      _envd_expand "${__in}"; __val=${REPLY}
    else
      _envd_expand "${__val}"; __val=${REPLY}
    fi
    export "${__name}=${__val}" || return 1

  else
    _envd_warn "${__ctx}: ignored line: ${__line}"
    return 1
  fi
}

envdloader() {
  local __dir=${1:-${SHELL_RC_ROOT_DIR:-${XDG_CONFIG_HOME:-${HOME}/.config}/shell}/env.d}
  local __f __out __line __n __rc=0 __ng=0
  local -a __files
  set --   # don't leak our arguments into sourced files

  # Glob without leaving the literal pattern behind; restore the shell option.
  shopt -q nullglob || { shopt -s nullglob; __ng=1; }
  __files=("${__dir}"/*)
  if (( __ng )); then shopt -u nullglob; fi

  for __f in "${__files[@]}"; do

    # Regular, readable files only (directories also pass -x / -r)
    [[ -f ${__f} && -r ${__f} ]] || continue
    if [[ ${ENVD_REQUIRE_EXEC:-1} == 1 && ! -x ${__f} ]]; then continue; fi

    case ${__f} in
      *~|*.bak|*.orig|*.swp|*.tmp)
        continue
        ;;

      *.bash)
        source "${__f}" || { _envd_warn "failed to source ${__f}"; __rc=1; }
        ;;

      *.bash.gpg)
        if ! command -v gpg >/dev/null 2>&1; then
          _envd_warn "gpg not found, skipping ${__f}"; __rc=1; continue
        fi
        __out=$(gpg --quiet --decrypt "${__f}") \
          || { _envd_warn "failed to decrypt ${__f}"; __rc=1; continue; }
        source /dev/stdin <<< "${__out}" \
          || { _envd_warn "failed to source ${__f}"; __rc=1; }
        __out=''   # don't keep decrypted secrets around
        ;;

      *)
        __n=0
        # "|| [[ -n line ]]" also processes a last line with no trailing newline
        while IFS= read -r __line || [[ -n ${__line} ]]; do
          (( ++__n ))
          __line=${__line%$'\r'}                                   # CRLF files
          __line=${__line#"${__line%%[![:blank:]]*}"}              # ltrim
          __line=${__line%"${__line##*[![:blank:]]}"}              # rtrim
          [[ -z ${__line} || ${__line} == \#* ]] && continue
          _envd_parse_line "${__line}" "${__f##*/}:${__n}" || __rc=1
        done < "${__f}"
        ;;
    esac
  done

  return "${__rc}"
}

