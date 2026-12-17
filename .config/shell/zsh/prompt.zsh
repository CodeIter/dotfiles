#!/usr/bin/env zsh

setopt PROMPT_SUBST
PROMPT=$'\n%F{white}%?%f > %F{yellow}%n%f @ %F{cyan}%m%f : %F{blue}%B%~%b%f > %F{yellow}%D{%a %e %B %Y} %D{%k %p}  %D{%k:%M:%S} @%D{%s} %D{%Z} %D{%z}%f > %F{magenta}%B$(uptime -p)%b%f > \n%F{red}%Bzsh $ZSH_VERSION%b%f %(1j. %F{green}jobs %j%f.) %F{blue}%B%1~%b%f %F{blue}$(git branch --show-current 2>/dev/null)%f %F{green}%B%#%b%f '

