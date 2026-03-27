#!/bin/bash -x
set -e

# Ensure we have  privileges or are root
if [ "$EUID" -ne 0 ]; then
  echo "This script must be run as root or with  privileges."
  exit 1
fi

TARGET_USER="ellis"
DEBIAN_FRONTEND=noninteractive 

# 1. Create User if it doesn't exist
if ! id "$TARGET_USER" &>/dev/null; then
    echo "User $TARGET_USER does not exist. Creating..."
    useradd -m "$TARGET_USER"
    passwd -d "$TARGET_USER"
    usermod -aG sudo "$TARGET_USER"
fi

USER_HOME=$(eval echo ~$TARGET_USER)

ln -sf /usr/share/zoneinfo/Europe/London /etc/localtime
echo "Europe/London" >/etc/timezone


# 2. Update and Install base packages
echo "Updating system and installing base packages..."
apt-get update
apt-get install -y \
    tzdata \
    zsh \
    fzf \
    neovim \
    bat \
    podman \
    git \
    curl \
    wget \
    direnv \
    jq \
    rsync \
    tar \
    unzip \
    build-essential \
    sed \
    btop

# Fix batcat for Debian
if command -v batcat &> /dev/null && ! command -v bat &> /dev/null; then
    ln -s $(which batcat) /usr/local/bin/bat
fi

# 3. Install Starship
if ! command -v starship &> /dev/null; then
    echo "Installing Starship..."
    curl -sS https://starship.rs/install.sh | sh
fi

# 4. Install zoxide
if ! command -v zoxide &> /dev/null; then
    echo "Installing zoxide..."
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
fi

# 5. Install lsd
if ! command -v lsd &> /dev/null; then
    echo "Installing lsd..."
    if ! apt-get install -y lsd; then
        echo "lsd not found in apt. Downloading latest release..."
        LSD_VER=$(curl -s https://api.github.com/repos/lsd-rs/lsd/releases/latest | grep '"tag_name":' | sed -E 's/.*"v([^"]+)".*/\1/')
        ARCH=$(dpkg --print-architecture)
        wget "https://github.com/lsd-rs/lsd/releases/download/v${LSD_VER}/lsd_${LSD_VER}_${ARCH}.deb" -O /tmp/lsd.deb || true
        if [ -f /tmp/lsd.deb ]; then
            dpkg -i /tmp/lsd.deb
            rm /tmp/lsd.deb
        fi
    fi
fi

# 6. Install git-delta
if ! command -v delta &> /dev/null; then
    echo "Installing git-delta..."
    if ! apt-get install -y git-delta; then
        echo "git-delta not found in apt. Downloading latest release..."
        DELTA_VER=$(curl -s https://api.github.com/repos/dandavison/delta/releases/latest | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')
        ARCH=$(dpkg --print-architecture)
        wget "https://github.com/dandavison/delta/releases/download/${DELTA_VER}/git-delta_${DELTA_VER}_${ARCH}.deb" -O /tmp/delta.deb || true
        if [ -f /tmp/delta.deb ]; then
            dpkg -i /tmp/delta.deb
            rm /tmp/delta.deb
        fi
    fi
fi

# Run user-scoped setup from a dedicated script (better formatting/syntax highlighting)
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
USER_SETUP_SCRIPT="${SCRIPT_DIR}/user-scoped-install.sh"

if [[ ! -x "${USER_SETUP_SCRIPT}" ]]; then
    echo "Missing executable user setup script: ${USER_SETUP_SCRIPT}"
    exit 1
fi

su - "${TARGET_USER}" -c "USER_HOME='${USER_HOME}' TARGET_USER='${TARGET_USER}' bash '${USER_SETUP_SCRIPT}'"

# Stop here so legacy inline/duplicate steps below are skipped.
exit 0



echo "Setup complete! Please restart your shell or log in as $TARGET_USER."
