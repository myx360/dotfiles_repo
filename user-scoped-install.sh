#!/bin/bash -x
set -e

# 7. Copy Dotfiles
mkdir $USER_HOME/gitrepos
git clone --separate-git-dir=$USER_HOME/gitrepos/dotfiles_repo https://git.ellis.lol/ellis/dotfiles_repo.git "$USER_HOME/gitrepos/dotfiles_workdir"
rsync -a --exclude='.git' "$USER_HOME/gitrepos/dotfiles_workdir/" "$USER_HOME/"

# 8. Install zsh plugins
echo "Installing zsh plugins..."
ZSH_SHARE="$USER_HOME/.local/share"
mkdir -p $ZSH_SHARE
if [ ! -d "$ZSH_SHARE/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_SHARE/zsh-autosuggestions"
fi
if [ ! -d "$ZSH_SHARE/zsh-fast-syntax-highlighting" ]; then
    git clone https://github.com/zdharma-continuum/fast-syntax-highlighting "$ZSH_SHARE/zsh-fast-syntax-highlighting"
fi



# 10. SSH Setup
echo "Setting up SSH authorized keys..."
mkdir -p "$USER_HOME/.ssh"
mkdir -p $ZSH_SHARE
chmod 700 "$USER_HOME/.ssh"

[[ -f "$USER_HOME/.ssh/authorized_keys" ]] && mv "$USER_HOME/.ssh/authorized_keys" "$USER_HOME/.ssh/authorized_keys.old"

curl -sS -L https://pk.ellis.lol > "$USER_HOME/.ssh/authorized_keys.new"

sort -u $USER_HOME/.ssh/authorized_keys.* -o "$USER_HOME/.ssh/authorized_keys" # Remove duplicates

chmod 600 "$USER_HOME/.ssh/authorized_keys"
chown "$TARGET_USER":"$TARGET_USER" "$USER_HOME/.ssh/authorized_keys"

chown -R "$TARGET_USER":"$TARGET_USER" "$USER_HOME"

# 11. Change Default Shell
echo "Changing default shell to zsh for $TARGET_USER..."
chsh -s $(which zsh)