#!/bin/bash
set -e

# Ensure we have sudo privileges or are root
if [ "$EUID" -ne 0 ]; then
  SUDO="sudo"
else
  SUDO=""
fi

TARGET_USER="ellis"

# 1. Create User if it doesn't exist
if ! id "$TARGET_USER" &>/dev/null; then
    echo "User $TARGET_USER does not exist. Creating..."
    $SUDO adduser --gecos "" "$TARGET_USER"
    $SUDO usermod -aG sudo "$TARGET_USER"
fi

USER_HOME=$(eval echo ~$TARGET_USER)

# 2. Update and Install base packages
echo "Updating system and installing base packages..."
$SUDO apt-get update
$SUDO apt-get install -y \
    zsh \
    fzf \
    neovim \
    bat \
    podman \
    podman-compose \
    git \
    curl \
    wget \
    direnv \
    jq \
    rsync \
    tar \
    unzip \
    build-essential \
    sed

# Fix batcat for Debian
if command -v batcat &> /dev/null && ! command -v bat &> /dev/null; then
    $SUDO ln -s $(which batcat) /usr/local/bin/bat
fi

# 3. Install Starship
if ! command -v starship &> /dev/null; then
    echo "Installing Starship..."
    curl -sS https://starship.rs/install.sh | $SUDO sh -s -- -y
fi

# 4. Install zoxide
if ! command -v zoxide &> /dev/null; then
    echo "Installing zoxide..."
    curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | $SUDO -u "$TARGET_USER" bash
fi

# 5. Install lsd
if ! command -v lsd &> /dev/null; then
    echo "Installing lsd..."
    if ! $SUDO apt-get install -y lsd; then
        echo "lsd not found in apt. Downloading latest release..."
        LSD_VER=$(curl -s https://api.github.com/repos/lsd-rs/lsd/releases/latest | grep '"tag_name":' | sed -E 's/.*"v([^"]+)".*/\1/')
        ARCH=$(dpkg --print-architecture)
        wget "https://github.com/lsd-rs/lsd/releases/download/v${LSD_VER}/lsd_${LSD_VER}_${ARCH}.deb" -O /tmp/lsd.deb || true
        if [ -f /tmp/lsd.deb ]; then
            $SUDO dpkg -i /tmp/lsd.deb
            rm /tmp/lsd.deb
        fi
    fi
fi

# 6. Install git-delta
if ! command -v delta &> /dev/null; then
    echo "Installing git-delta..."
    if ! $SUDO apt-get install -y git-delta; then
        echo "git-delta not found in apt. Downloading latest release..."
        DELTA_VER=$(curl -s https://api.github.com/repos/dandavison/delta/releases/latest | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')
        ARCH=$(dpkg --print-architecture)
        wget "https://github.com/dandavison/delta/releases/download/${DELTA_VER}/git-delta_${DELTA_VER}_${ARCH}.deb" -O /tmp/delta.deb || true
        if [ -f /tmp/delta.deb ]; then
            $SUDO dpkg -i /tmp/delta.deb
            rm /tmp/delta.deb
        fi
    fi
fi

# 7. Install zsh plugins
echo "Installing zsh plugins..."
ZSH_SHARE="$USER_HOME/.local/share"
$SUDO -u "$TARGET_USER" mkdir -p "$ZSH_SHARE"
if [ ! -d "$ZSH_SHARE/zsh-autosuggestions" ]; then
    $SUDO -u "$TARGET_USER" git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_SHARE/zsh-autosuggestions"
fi
if [ ! -d "$ZSH_SHARE/zsh-fast-syntax-highlighting" ]; then
    $SUDO -u "$TARGET_USER" git clone https://github.com/zdharma-continuum/fast-syntax-highlighting "$ZSH_SHARE/zsh-fast-syntax-highlighting"
fi

# 8. Copy Dotfiles
echo "Copying dotfiles to $USER_HOME..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

FILES_TO_COPY=(".aliases.sh" ".custom_commands.sh" ".env.sh" ".fzf_preview_funcs.sh" ".gitconfig" ".zshrc")
for file in "${FILES_TO_COPY[@]}"; do
    if [ -f "$SCRIPT_DIR/$file" ]; then
        $SUDO cp "$SCRIPT_DIR/$file" "$USER_HOME/"
        $SUDO chown "$TARGET_USER:$TARGET_USER" "$USER_HOME/$file"
    fi
done

if [ -d "$SCRIPT_DIR/config" ]; then
    $SUDO cp -r "$SCRIPT_DIR/config" "$USER_HOME/.config"
    $SUDO chown -R "$TARGET_USER:$TARGET_USER" "$USER_HOME/.config"
fi

# 9. Adapt .zshrc for Linux Environment
echo "Adapting .zshrc for Debian/Ubuntu environments..."
ZSHRC="$USER_HOME/.zshrc"
if [ -f "$ZSHRC" ]; then
    # Comment out macOS specific brew eval
    $SUDO sed -i 's|^eval "$(/opt/homebrew/bin/brew shellenv)"|# eval "$(/opt/homebrew/bin/brew shellenv)"|g' "$ZSHRC"
    # Update direnv path
    $SUDO sed -i 's|/opt/homebrew/bin/direnv|direnv|g' "$ZSHRC"
    # Update zsh plugin paths
    $SUDO sed -i "s|/opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh|$ZSH_SHARE/zsh-autosuggestions/zsh-autosuggestions.zsh|g" "$ZSHRC"
    $SUDO sed -i "s|/opt/homebrew/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh|$ZSH_SHARE/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh|g" "$ZSHRC"
    # Remove macOS gnubin paths
    $SUDO sed -i 's|^export PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:$PATH"||g' "$ZSHRC"
    $SUDO sed -i 's|^export PATH="/opt/homebrew/opt/gnu-sed/libexec/gnubin:$PATH"||g' "$ZSHRC"
    
    # Ensure ~/.local/bin is in PATH for zoxide and other user binaries
    if ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$ZSHRC"; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' | $SUDO -u "$TARGET_USER" tee -a "$ZSHRC" > /dev/null
    fi
fi

# 10. SSH Setup
echo "Setting up SSH authorized keys..."
$SUDO -u "$TARGET_USER" mkdir -p "$USER_HOME/.ssh"
$SUDO -u "$TARGET_USER" chmod 700 "$USER_HOME/.ssh"

TMP_KEYS=$(mktemp)
curl -sS https://pk.ellis.lol > "$TMP_KEYS"
$SUDO -u "$TARGET_USER" touch "$USER_HOME/.ssh/authorized_keys"

# Only append if not already present
while IFS= read -r key; do
    if [ -n "$key" ] && ! grep -qF "$key" "$USER_HOME/.ssh/authorized_keys"; then
        echo "$key" | $SUDO -u "$TARGET_USER" tee -a "$USER_HOME/.ssh/authorized_keys" > /dev/null
    fi
done < "$TMP_KEYS"

$SUDO -u "$TARGET_USER" chmod 600 "$USER_HOME/.ssh/authorized_keys"
rm -f "$TMP_KEYS"

# 11. Change Default Shell
echo "Changing default shell to zsh for $TARGET_USER..."
$SUDO chsh -s $(which zsh) "$TARGET_USER"

echo "Setup complete! Please restart your shell or log in as $TARGET_USER."
