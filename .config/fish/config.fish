
test -f ~/.config/fish/local.fish; and source ~/.config/fish/local.fish

# SSH Agent (interactive shells only, requires SSH_KEY from local.fish)
# Put in ~/.config/fish/local.fish a path to your ssh key : set -gx SSH_KEY ~/.ssh/id_XXXXXX
if status is-interactive; and test -n "$SSH_KEY"
    if test -z "$SSH_AUTH_SOCK"
        eval (ssh-agent -c) > /dev/null
    end
    ssh-add -l > /dev/null 2>&1
    or ssh-add $SSH_KEY 2>/dev/null
end

if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# overwrite greeting
function fish_greeting
  fastfetch
  echo Ready Master $USER
end

if test -f /usr/share/doc/pkgfile/command-not-found.fish
  source /usr/share/doc/pkgfile/command-not-found.fish
end

set -gx PATH ~/Projects/shellscript.git/bin $PATH
set -gx PATH ~/.local/bin $PATH
set -gx PATH $PATH ~/.local/share/gem/ruby/3.4.0/bin
set -gx PATH $PATH ~/go/bin
set -gx PATH $PATH /opt/flutter/bin

set -gx NVM_DIR ~/.nvm
bass source ~/.nvm/nvm.sh --no-use
nvm use default --silent
