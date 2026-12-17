#!/usr/bin/env bash

editor() {
  local -a text_editor binary_editor
  local file encoding

  # Split the commands into arrays so they can be run safely without eval.
  # Note: values like "code --wait" work, but paths containing spaces need a wrapper script.
  read -r -a text_editor <<< "${VISUAL:-${EDITOR:-vi}}"
  read -r -a binary_editor <<< "${BINARY_EDITOR:-vim -b}"

  # Zero or several arguments: always use the text editor.
  if (( $# != 1 )); then
    "${text_editor[@]}" "$@"
    return
  fi

  file=$1

  # Stop a filename beginning with "-" from being read as an option.
  [[ $file == -* ]] && file="./$file"

  # Only inspect existing, non-empty files. Empty and new files open in the text editor.
  if [[ -s $file ]] && command -v file >/dev/null 2>&1; then
    encoding=$(file -b --mime-encoding -- "$file")
    if [[ $encoding == binary ]]; then
      "${binary_editor[@]}" "$file"
      return
    fi
  fi

  "${text_editor[@]}" "$file"
}

