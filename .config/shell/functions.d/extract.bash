#!/usr/bin/env bash

extract() {
    if [ -f "${1}" ] ; then
        case "${1}" in
            *.tar.bz2|*.tbz2|*.tbz)              tar xvjf "${1}" ;;
            *.tar.gz|*.tgz)                      tar xvzf "${1}" ;;
            *.tar.xz|*.txz)                      tar xvJf "${1}" ;;
            *.tar.lzma|*.tlz)                    tar --lzma -xvf "${1}" ;;
            *.tar.lz)                            tar --lzip -xvf "${1}" ;;
            *.tar.lzo)                           tar -I lzop -xvf "${1}" ;;
            *.tar.lz4)                           tar -I lz4 -xvf "${1}" ;;
            *.tar.zst|*.tzst)                    tar --zstd -xvf "${1}" ;;
            *.tar.Z|*.taz)                       tar xvf "${1}" ;;
            *.tar)                               tar xvf "${1}" ;;
            *.bz2)                               bunzip2 "${1}" ;;
            *.gz)                                gunzip "${1}" ;;
            *.xz)                                unxz "${1}" ;;
            *.lzma)                              unlzma "${1}" ;;
            *.lz)                                lzip -d "${1}" ;;
            *.lzo)                               lzop -d "${1}" ;;
            *.lz4)                               lz4 -d "${1}" ;;
            *.zst|*.zstd)                        unzstd "${1}" ;;
            *.Z)                                 uncompress "${1}" ;;
            *.zip|*.jar|*.apk|*.cbz)             unzip "${1}" ;;
            *.rar|*.cbr)                         unrar x "${1}" ;;
            *.7z)                                7z x "${1}" ;;
            *.cpio)                              cpio -idv < "${1}" ;;
            *.iso|*.img|*.cab|*.arj|*.lzh|*.lha|*.rpm|*.deb|*.dmg)  7z x "${1}" ;;
            *)  echo "Unknown archive format: ${1}" ;;
        esac
    else
        echo "${1} is not a valid file"
    fi
}

