#!/usr/bin/env fish

function fish_prompt
    set -l last_status $status
    set -l jobs_count (count (jobs -c))
    set -l branch (git branch --show-current 2>/dev/null)
    set -l uptime_text (uptime -p)
    set -l now (date '+%a %e %B %Y %l %p  %k:%M:%S @%s %Z %z')
    set -l path (string replace -r -- '^'(string escape --style=regex -- $HOME) '~' $PWD)
    set -l dir (test "$PWD" = "$HOME"; and echo '~'; or basename "$PWD")
    set -l sign (test (id -u) -eq 0; and echo '#'; or echo '$')

    echo

    set_color white; echo -n $last_status; set_color normal
    echo -n ' > '
    set_color -o yellow; echo -n $USER; set_color normal
    echo -n ' @ '
    set_color cyan; echo -n (prompt_hostname); set_color normal
    echo -n ' : '
    set_color -o blue; echo -n $path; set_color normal
    echo -n ' > '

    echo

    set_color yellow; echo -n $now; set_color normal
    echo -n ' > '
    set_color -o magenta; echo -n $uptime_text; set_color normal
    echo ' > '

    set_color -o red; echo -n "fish $version"; set_color normal
    echo -n ' '
    if test $jobs_count -gt 0
        set_color green; echo -n "jobs $jobs_count"; set_color normal
        echo -n ' '
    end
    set_color -o blue; echo -n $dir; set_color normal
    echo -n ' '
    if test -n "$branch"
        set_color blue; echo -n $branch; set_color normal
        echo -n ' '
    end
    set_color -o green; echo -n $sign; set_color normal
    echo -n ' '
end

