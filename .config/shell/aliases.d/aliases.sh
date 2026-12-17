#!/usr/bin/env sh

# bash command aliases
alias execbash="exec bash -ilo pipefail"

# autocorrect spelling error
alias aluas='alias'
alias gut='git'
alias chmid='chmod'
alias vin='vim'
alias echi='echo'

# type, which and whereis
alias ty='type'
alias w='which'
alias wh='whereis'

# Switch readline edit mode
alias setvi="set -o vi"
alias setemacs="set -o emacs"
alias setedittoggle="set -o | grep -qiE 'vi\s+off' && setvi || setemacs"

# enable color support in the terminal
if command -v dircolors >/dev/null 2>&1; then
  if test -r "${HOME}/.dircolors"; then
    eval "$(dircolors -b "${HOME}/.dircolors")"
  else
    eval "$(dircolors -b)"
  fi
  alias ls='ls --color=auto'
  alias grep='grep --color=auto'
  alias fgrep='fgrep --color=auto'
  alias egrep='egrep --color=auto'
  alias diff='diff --color=auto'
  alias eza='eza --color=auto'
fi

# Define an alias to exit
alias bye='exit'
alias xx='exit'
alias x='exit'
alias close='exit'
alias quit='exit'
alias logout='exit'
alias lout='exit'

# Define an alias to sleep screen saver
alias s="cmatrix -abs"
alias ssr="cmatrix -abs"

# lolcat aliases
alias lolcat='lolcat -a'

# spark aliases
alias sparkc='(command -v spark &> /dev/null && command spark || command cat ; ) | (command -v lolcat &> /dev/null && command lolcat -a || command cat ; )'
alias spark='spark'

# Define an alias to clear the terminal screen
alias clearc='command clear ; echo ; seq 1 "$(tput cols)" | sort -R | sparkc ; echo'
alias cc='clearc'
alias clsc='clearc'
alias c='clearc'
alias cls='clearc'
#alias clear='cc'

# Define an alias to show shell history
alias h='history'

# Show a list of recent commands
alias hist='history | awk '"'"'{$1=""; print $0}'"'"' | sort | uniq -c | sort -nr | head -20'

# ls aliases
alias ls='ls -CF --color=auto --group-directories-first'
alias l='ls -CF --color=auto --group-directories-first'
alias ll='ls -Falh --color=auto --group-directories-first'
alias la='ls -FA --color=auto --group-directories-first'
alias l.='ls -d .* --color=auto --group-directories-first'

# eza aliases
alias eza='eza -F --color=auto --group-directories-first --icons --git --git-repos'
alias lz='eza -F --color=auto --group-directories-first --icons --git --git-repos'
alias llz='eza -F -alh --color=auto --group-directories-first --icons --git --git-repos'
alias laz='eza -F -A --color=auto --group-directories-first --icons --git --git-repos'
alias lz.='eza -d .* --color=auto --group-directories-first --icons --git --git-repos'
alias treez='eza --color=auto --group-directories-first --tree --git --git-repos --icons --header -F'
alias treenz='eza --color=auto --group-directories-first --tree --git --git-ignore  --git-repos --icons --header -F'

# navigation aliases
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias .......='cd ../../../../../..'

# Define an alias to quickly go to the root directory
alias root='cd /'

# Define an alias to quickly go to the home directory
alias home='cd ${HOME}'

# Define an alias to quickly switch to the previous directory
alias back='cd ${OLDPWD}'

# Enhanced File Operations Aliases
alias rm="rm -vi"
alias mv="mv -vi"
alias cp="cp -via"
alias ln="ln -v"
alias mkdir="mkdir -v"
alias less="less -RSN"
alias rename="rename -vi"
alias rn="rename"
alias chmod="chmod -c"

# Override grep with ripgrep
#alias grep='rg'
# Override grep with ack
#alias grep='ack'
# Override grep with the silver searcher
#alias grep='ag'

# Grep alternative aliases
alias ripgrep=rg
alias rgrep=rg
alias kgrep=ack
alias agrep=ag
alias ss=ag

# cat & which files, see ~/.config/shell/functions.d/which-cat.bash
alias catw='which-cat --cat'
alias batw='which-cat'

# bat linux cat utility alternative aliases
alias bato='LESS= PAGER= bat'
alias batno='LESS= PAGER= bat'
alias batnop='LESS= PAGER= bat'
alias batnopager='LESS= PAGER= bat'
alias batout='LESS= PAGER= bat'
alias batman='bat -l man'
alias batbash='bat -l bash'
alias batdown='bat -l markdown'
alias batdiff='bat -l diff'

# Define an alias to quickly search for a file
alias f='find . -name'

# Define an alias to quickly search for a process
alias psgrep='ps -Hef | grep'

# Define an alias to get running process as a tree
alias ps='ps -Hf'

# Define an alias to quickly kill a process by name
alias killp='pkill'

# Define an alias to show the size of a file or directory
alias duh='du -sh'
alias dfh='df -hsc'
alias du='du -h'
alias df='df -h'

# Show a list of available disk space
alias diskspace='du -ch --max-depth=1'

# Define an alias to quickly open a new file in the current directory using editor
alias ed='ed -p "ed> "'
alias vi='vim'
alias vimb='vim -b'
alias editor='editor'
alias edit='editor'
alias open='editor'
alias e='editor'
alias o='editor'
alias editor.='editor ./'
alias edit.='editor.'
alias open.='editor.'
alias e.='editor.'
alias o.='editor.'

# universal system package manager
# upm function
#alias pkgs="upm"
#alias pkg="upm"
#alias installpkg="upm"

# Display the full current date and time
alias fulldate='date +"%A %_d %B %Y year:%q/4 week:%V/53 days:%j/366 day:%u %_I %P %_H:%M:%S:%N @%s %Z %:::z"'
alias fulldate2='date +"%a %d %b %Y %l %p %H:%M:%S %s %::z %Z"'
# Display the current date and time
alias now='date +"%d-%m-%Y %H:%M:%S"'
# Display the current date only
alias dateonly='date +"%d-%m-%Y"'
# Display the current time only
alias timeonly='date +"%H:%M:%S"'
# Display the current timestamp (in seconds since the Unix epoch)
alias timestamp='date +%s'
# Display the current calendar week number
alias week='date +"%V"'

# docker aliases
alias dps='docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dstop='docker stop $(docker ps -aq)'
alias drm='docker rm $(docker ps -aq)'

# all mac/ip addresses
alias myip='ip -br addr show up | grep UP'

# tree without .git & node_modules
alias treen="tree -a -I .git -I vendor -I node_modules -I .node_modules -I .venv -I __pycache__ -I pytest_cache -I target -I build --gitignore"

# find without .git & node_modules
alias findngit='find . -iname .git -prune'
alias findnodegit='findngit -o -iname node_modules -prune -o -iname .node_modules -prune'
alias findngitprint='findngit -o -print'
alias findnodegitprint='findnodegit -o -print'

# Termux aliases
alias tx-clip-set='termux-clipboard-set'
alias tx-clip-get='termux-clipboard-get'
alias txclipset='tx-clip-set'
alias txclipget='tx-clip-get'
#alias tx-clips='tx-clip-set'
#alias tx-clipg='tx-clip-get'
#alias txclips='tx-clip-set'
#alias txclipg='tx-clip-get'
alias tx-open='termux-share'
alias tx-share='termux-share'
alias tx-o='tx-share'
alias tx-s='tx-share'
alias tx-arch='uname -a ; uname -m ; getprop ro.product.cpu.abi'
alias tx-r='termux-microphone-record.sh --start'
alias tx-ro='OUTPUT_DIR=~/storage/shared/Audios/Recordings tx-r'
alias tx-rq='termux-microphone-record.sh --stop'
alias tx-ri='termux-microphone-record.sh --info'
alias tx-rn='termux-microphone-record.sh --notification'
alias tx-ron='OUTPUT_DIR=~/storage/shared/Audios/Recordings tx-rn'
alias tx-rx='termux-microphone-record.sh --rm-notification'
alias tx-rec='termux-microphone-record'

# Gradle aliases
alias gradle='gradle --gradle-user-home="${HOME}/.gradle" --daemon --profile --parallel -PmaxParallelForks=$(nproc) --max-workers=$(nproc) --build-cache --configuration-cache --export-keys --dependency-verification=strict --configure-on-demand'
alias gradleoffline='gradle --offline'
alias gradlewatch='gradle --continuous --watch-fs'
alias gradlewatchoffline='gradleoffline --continuous --watch-fs'
alias gradlewrapper='sh gradlew'

# Password generator aliases
alias pwgenrand='pwgen -1Bscny 20 50 | shuf | shuf | shuf | head -n 1'
alias urandomgen='tr -dc "[:print:]" < /dev/urandom | head -c 20'

# remind alias
alias rem='rem -gaad'
alias remprivate='rem -iprivate=1 -gaad'
alias remsecret='rem -isecret=1 -gaad'
