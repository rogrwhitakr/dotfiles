# .bashrc
# start="$(date +%s)"

# make it work on:
# - linux
# - wsl
DOTFILES="${DOTFILES:-$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")}"

# Source global definitions
if [ -f /etc/bashrc ]; then
	. /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]
then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# load all snippets from bashrc.d next to this file
if [ -d "$DOTFILES/.bashrc.d" ]; then
    for f in "$DOTFILES"/.bashrc.d/*.sh; do
        [ -r "$f" ] && source <(tr -d '\r' < "$f")
    done
    unset f
fi

# time it all
end="$(date +%s)"
runtime=$((end-start))

echo "script load execution took "${runtime}" seconds"
working_directory="$(pwd)"
echo "working_directory: "${working_directory}""
print LINE