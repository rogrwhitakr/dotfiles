# make it work on:
# - linux
# - wsl
DOTFILES="${DOTFILES:-$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")}"

# .bashrc
start="$(date +%s)"

# Source global definitions
if [ -f /etc/bashrc ]; then
	. /etc/bashrc
fi

after_global="$(date +%s)"

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]
then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

after_init="$(date +%s)"
# User specific aliases and functions

# load all snippets from bashrc.d next to this file
if [ -d "$DOTFILES/.bashrc.d" ]; then
    for f in "$DOTFILES"/.bashrc.d/*.sh; do
        [ -r "$f" ] && source <(tr -d '\r' < "$f")
    done
    unset f
fi


after_northern_lights="$(date +%s)"

# virsh nano editor
export EDITOR=/usr/bin/nano

after_completed="$(date +%s)"

# time it all
end="$(date +%s)"
runtime=$((end-start))
echo "script load execution took "${runtime}" seconds?"
echo "global load took "$((after_global - start))" seconds"
echo "init load took "$((after_init - start))" seconds"
echo "Northern-lights load took "$((after_northern_lights - start))" seconds"
echo "completed load took "$((after_completed - start))" seconds"
echo "start: "${start}", end: "${end}""

working_directory="$(pwd)"
echo "working_directory: "${working_directory}""
echo "${DOTFILES}"
