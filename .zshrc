eval "$(/opt/homebrew/bin/brew shellenv)"

export CONFIG_DIR="${HOME:-~}/config"

source ${HOME:-~}/.env
source ${HOME:-~}/.aliases
source ${HOME:-~}/.custom_commands

src_init() {
    if which $1 2>/dev/null 1>&2 && ! source ${CONFIG_DIR}/.$1 2>/dev/null 1>&2 ; then
	    eval "$( eval "$@" )"
    fi
}


src_init fzf --zsh
src_init zoxide init zsh


eval "$(starship init zsh)"

# eval "$(ssh-agent -s)"

_direnv_hook() {
  trap -- '' SIGINT
  eval "$("/opt/homebrew/bin/direnv" export zsh)"
  trap - SIGINT
}
typeset -ag precmd_functions
if (( ! ${precmd_functions[(I)_direnv_hook]} )); then
  precmd_functions=(_direnv_hook $precmd_functions)
fi
typeset -ag chpwd_functions
if (( ! ${chpwd_functions[(I)_direnv_hook]} )); then
  chpwd_functions=(_direnv_hook $chpwd_functions)
fi

export PATH="$PATH:/Users/ellis/.lmstudio/bin"
export PATH="/Users/ellis/.codeium/windsurf/bin:$PATH"
export PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:$PATH"
export PATH="/opt/homebrew/opt/gnu-sed/libexec/gnubin:$PATH"


# zsh auto-completions
autoload -Uz compinit
compinit

plugins=(ssh-agent git fzf zoxide)

source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
