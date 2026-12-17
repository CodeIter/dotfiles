#!/usr/bin/env bash

gpg_edit() {

    local encrypted_file="${1}"
    shift

    local temp_file="${encrypted_file}.tmp"

    # Decrypt the file to a temporary file in the same directory
    gpg --decrypt "${encrypted_file}" > "${temp_file}"

    # Edit the temporary file
    ${EDITOR} "${temp_file}"

    # Re-encrypt the edited file and overwrite the original
    gpg --encrypt "${@}" -o "${encrypted_file}" "${temp_file}"

    # Securely remove the temporary file
    if command -v srm > /dev/null 2>&1 ; then
        srm "${temp_file}"
    else
        dd if=/dev/zero of="${temp_file}" status=none
        rm "${temp_file}"
    fi

}

gpg_cat() {
    local encrypted_file="${1}"
    gpg --decrypt "${encrypted_file}"
}

