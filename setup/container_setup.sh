#!/bin/sh
# === DECK Adventure Container Setup ===
# Complete setup script for Alpine Linux container

set -e  # Exit on error

echo "╔════════════════════════════════════════════╗"
echo "║   DECK Adventure - Container Setup         ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# === 1. Update package manager ===
echo "📦 Updating package manager..."
apk update
apk upgrade
echo "   ✅ Package manager updated"
echo ""

# === 2. Install system packages ===
echo "📦 Installing system packages..."
apk add \
    python3 \
    py3-pip \
    zsh \
    git \
    curl \
    wget \
    jq \
    ncurses \
    ca-certificates \
    bash

echo "   ✅ System packages installed"
echo ""

# === 3. Install Python packages ===
echo "🐍 Installing Python packages..."
pip3 install --no-cache-dir inotify-simple
echo "   ✅ Python packages installed"
echo ""

# === 4. Install aichat ===
echo "🤖 Installing aichat..."

# Detect architecture
ARCH=$(uname -m)
case $ARCH in
    x86_64)
        AICHAT_ARCH="x86_64-unknown-linux-musl"
        ;;
    aarch64)
        AICHAT_ARCH="aarch64-unknown-linux-musl"
        ;;
    *)
        echo "   ❌ Unsupported architecture: $ARCH"
        echo "   You'll need to build aichat from source"
        exit 1
        ;;
esac

# Download latest aichat binary
AICHAT_VERSION="0.22.0"  # Update this as needed
AICHAT_URL="https://github.com/sigoden/aichat/releases/download/v${AICHAT_VERSION}/aichat-v${AICHAT_VERSION}-${AICHAT_ARCH}.tar.gz"

echo "   Downloading aichat v${AICHAT_VERSION} for ${AICHAT_ARCH}..."
cd /tmp
wget -q "$AICHAT_URL" -O aichat.tar.gz

echo "   Extracting..."
tar -xzf aichat.tar.gz
mv aichat /usr/local/bin/
chmod +x /usr/local/bin/aichat
rm aichat.tar.gz

echo "   ✅ aichat installed"
aichat --version
echo ""

# === 5. Create directory structure ===
echo "📁 Creating directory structure..."
mkdir -p /persistent
mkdir -p /home/stranger/.deck
mkdir -p /home/stranger/tutorials
mkdir -p /home/stranger/.zsh
mkdir -p /home/stranger/.config/aichat/roles
mkdir -p /usr/local/bin

echo "   ✅ Directory structure created"
echo ""

# === 6. Set up user ===
echo "👤 Setting up stranger user..."
if ! id stranger >/dev/null 2>&1; then
    adduser -D -s /bin/zsh stranger
    echo "   ✅ User 'stranger' created"
else
    echo "   ⚠️  User 'stranger' already exists"
fi
echo ""

# === 7. Change default shell to ZSH ===
echo "🐚 Setting ZSH as default shell..."
if [ -f /bin/zsh ]; then
    # Change root shell
    chsh -s /bin/zsh root 2>/dev/null || true
    # Change stranger shell
    chsh -s /bin/zsh stranger 2>/dev/null || true
    echo "   ✅ ZSH set as default shell"
else
    echo "   ❌ ZSH not found"
fi
echo ""

# === 8. Set permissions ===
echo "🔒 Setting permissions..."
chown -R stranger:stranger /home/stranger
chmod 755 /home/stranger
echo "   ✅ Permissions set"
echo ""

echo "╔════════════════════════════════════════════╗"
echo "║   ✅ Container setup complete!             ║"
echo "╚════════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo "  1. Run: ./install_zsh_plugins.sh (as stranger user)"
echo "  2. Copy config files to appropriate locations"
echo "  3. Start the daemon"
echo ""
