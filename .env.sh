
export CONFIG_DIR="${HOME:-~}/config"
export GITREPOS="${HOME:-~}/gitrepos"
export UNICORN_URL="unicorn.local"
export UNICORN_SSH="ellis@${UNICORN_URL}"
export GITLAB_HOSTNAME="git.ellis.lol"
export GITLAB_URL="https://${GITLAB_HOSTNAME}"
export GITLAB_SSH="git@${GITLAB_HOSTNAME}"
export GITLAB_GROUP="ellis"
export GITLAB_GROUP_URL="${GITLAB_URL}/${GITLAB_GROUP}"
export PUBLIC_SSH_KEY_URL="https://pk.ellis.lol"


export FZF_DEFAULT_OPTS="--ansi --preview-window 'right:60%'"
export EDITOR='nvim'

export HISTFILE=~/.history
export HISTSIZE=30000
export SAVEHIST=30000
setopt appendhistory


