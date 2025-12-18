eval "$(/opt/homebrew/bin/brew shellenv)"

. ~/.dotfiles/.zoxide

#eval "$(zoxide init zsh)"
eval "$(starship init zsh)"

# eval "$(ssh-agent -s)"

source ${HOME:-~}/.env
source ${HOME:-~}/.aliases
source ${HOME:-~}/.custom_commands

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


# source ~/.dotfiles/.fzfrc

# zsh auto-completions
autoload -Uz compinit
compinit

plugins=(ssh-agent git fzf zoxide)

source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
