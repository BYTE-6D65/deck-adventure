#!/bin/bash
# === DECK Adventure - Master Installer ===
# Automatically detects OS and init system, then installs DECK Adventure
# Supports: Alpine (OpenRC), Ubuntu/Debian/RHEL/Fedora (systemd)

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}   DECK Adventure - Installation Wizard    ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   Educational RHCSA Training System       ${CYAN}║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}❌ This script must be run as root${NC}"
    echo "   Please run: sudo $0"
    exit 1
fi

# Detect OS
detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        OS_VERSION=$VERSION_ID
        OS_NAME=$NAME
    elif [ -f /etc/alpine-release ]; then
        OS="alpine"
        OS_VERSION=$(cat /etc/alpine-release)
        OS_NAME="Alpine Linux"
    else
        echo -e "${RED}❌ Unable to detect OS${NC}"
        exit 1
    fi
}

# Detect init system
detect_init_system() {
    if [ -d /run/systemd/system ]; then
        INIT_SYSTEM="systemd"
    elif [ -f /sbin/openrc ]; then
        INIT_SYSTEM="openrc"
    elif [ -f /etc/init.d/rcS ]; then
        INIT_SYSTEM="sysvinit"
    else
        INIT_SYSTEM="unknown"
    fi
}

# Detect package manager
detect_package_manager() {
    if command -v apk >/dev/null 2>&1; then
        PKG_MANAGER="apk"
    elif command -v apt >/dev/null 2>&1; then
        PKG_MANAGER="apt"
    elif command -v dnf >/dev/null 2>&1; then
        PKG_MANAGER="dnf"
    elif command -v yum >/dev/null 2>&1; then
        PKG_MANAGER="yum"
    else
        echo -e "${RED}❌ No supported package manager found${NC}"
        exit 1
    fi
}

# Display system info
display_system_info() {
    echo -e "${CYAN}🔍 System Detection:${NC}"
    echo "   OS: $OS_NAME ($OS $OS_VERSION)"
    echo "   Init System: $INIT_SYSTEM"
    echo "   Package Manager: $PKG_MANAGER"
    echo ""
}

# Install dependencies based on package manager
install_dependencies() {
    echo -e "${CYAN}📦 Installing system dependencies...${NC}"

    case $PKG_MANAGER in
        apk)
            apk update
            apk add python3 py3-pip zsh git curl wget jq ncurses ca-certificates bash
            ;;
        apt)
            apt-get update
            apt-get install -y python3 python3-pip zsh git curl wget jq ncurses-term ca-certificates
            ;;
        dnf|yum)
            $PKG_MANAGER install -y python3 python3-pip zsh git curl wget jq ncurses ca-certificates
            ;;
    esac

    echo -e "${GREEN}   ✅ System dependencies installed${NC}"
}

# Install Python packages
install_python_packages() {
    echo -e "${CYAN}🐍 Installing Python packages...${NC}"
    pip3 install --break-system-packages inotify-simple 2>/dev/null || pip3 install inotify-simple
    echo -e "${GREEN}   ✅ Python packages installed${NC}"
}

# Install aichat
install_aichat() {
    echo -e "${CYAN}🤖 Installing aichat...${NC}"

    ARCH=$(uname -m)
    AICHAT_VERSION="0.22.0"

    case $ARCH in
        x86_64)
            if [ "$OS" = "alpine" ]; then
                AICHAT_ARCH="x86_64-unknown-linux-musl"
            else
                AICHAT_ARCH="x86_64-unknown-linux-gnu"
            fi
            ;;
        aarch64)
            # Both Alpine and others use musl for aarch64 in this case
            AICHAT_ARCH="aarch64-unknown-linux-musl"
            ;;
        *)
            echo -e "${YELLOW}   ⚠️  Unsupported architecture: $ARCH${NC}"
            echo "   You'll need to build aichat from source"
            return 1
            ;;
    esac

    AICHAT_URL="https://github.com/sigoden/aichat/releases/download/v${AICHAT_VERSION}/aichat-v${AICHAT_VERSION}-${AICHAT_ARCH}.tar.gz"

    cd /tmp
    wget -q "$AICHAT_URL" -O aichat.tar.gz
    tar -xzf aichat.tar.gz
    mv aichat /usr/local/bin/
    chmod +x /usr/local/bin/aichat
    rm aichat.tar.gz

    echo -e "${GREEN}   ✅ aichat installed${NC}"
    aichat --version
}

# Create user
create_user() {
    echo -e "${CYAN}👤 Setting up stranger user...${NC}"

    if id "stranger" >/dev/null 2>&1; then
        echo -e "${YELLOW}   ⚠️  User 'stranger' already exists${NC}"
    else
        useradd -m -s /bin/zsh stranger 2>/dev/null || adduser -D -s /bin/zsh stranger
        echo -e "${GREEN}   ✅ User 'stranger' created${NC}"
    fi
}

# Create directory structure
create_directories() {
    echo -e "${CYAN}📁 Creating directory structure...${NC}"

    mkdir -p /persistent
    mkdir -p /home/stranger/.deck
    mkdir -p /home/stranger/tutorials
    mkdir -p /home/stranger/.zsh
    mkdir -p /home/stranger/.config/aichat/roles
    mkdir -p /var/log/deck

    echo -e "${GREEN}   ✅ Directory structure created${NC}"
}

# Deploy DECK files
deploy_files() {
    echo -e "${CYAN}📋 Deploying DECK Adventure files...${NC}"

    # Deploy daemon
    cp "$SCRIPT_DIR/bin/deck-daemon.py" /usr/local/bin/deck-daemon
    chmod +x /usr/local/bin/deck-daemon

    # Deploy BYTE wrapper
    cp "$SCRIPT_DIR/bin/byte-wrapper.py" /usr/local/bin/byte
    chmod +x /usr/local/bin/byte

    # Deploy configs
    cp "$SCRIPT_DIR/config/zshrc" /home/stranger/.zshrc
    cp "$SCRIPT_DIR/config/aichat_config.yaml" /home/stranger/.config/aichat/config.yaml
    cp "$SCRIPT_DIR/config/byte_role.md" /home/stranger/.config/aichat/roles/byte.md

    # Deploy game content
    if [ -d "$SCRIPT_DIR/content" ]; then
        cp -r "$SCRIPT_DIR/content/"* /home/stranger/ 2>/dev/null || true
    fi

    # Set permissions
    chown -R stranger:stranger /home/stranger
    chmod 755 /home/stranger

    echo -e "${GREEN}   ✅ DECK files deployed${NC}"
}

# Install ZSH plugins
install_zsh_plugins() {
    echo -e "${CYAN}🐚 Installing ZSH plugins...${NC}"

    su - stranger -c "bash $SCRIPT_DIR/setup/install_zsh_plugins.sh"

    echo -e "${GREEN}   ✅ ZSH plugins installed${NC}"
}

# Setup daemon service
setup_daemon_service() {
    echo -e "${CYAN}⚙️  Setting up DECK daemon service...${NC}"

    case $INIT_SYSTEM in
        systemd)
            cp "$SCRIPT_DIR/setup/deck-daemon.service" /etc/systemd/system/
            systemctl daemon-reload
            systemctl enable deck-daemon
            systemctl start deck-daemon
            echo -e "${GREEN}   ✅ Daemon service configured (systemd)${NC}"
            ;;
        openrc)
            cp "$SCRIPT_DIR/setup/deck-daemon.openrc" /etc/init.d/deck-daemon
            chmod +x /etc/init.d/deck-daemon
            rc-update add deck-daemon default
            rc-service deck-daemon start
            echo -e "${GREEN}   ✅ Daemon service configured (OpenRC)${NC}"
            ;;
        *)
            echo -e "${YELLOW}   ⚠️  Unknown init system, starting daemon manually${NC}"
            nohup /usr/local/bin/deck-daemon --watch /home/stranger --interval 2 > /var/log/deck/daemon.log 2>&1 &
            ;;
    esac
}

# Verify installation
verify_installation() {
    echo ""
    echo -e "${CYAN}🔍 Verifying installation...${NC}"

    # Check daemon
    if pgrep -f "deck-daemon" > /dev/null; then
        echo -e "${GREEN}   ✅ DECK daemon is running${NC}"
    else
        echo -e "${RED}   ❌ DECK daemon is not running${NC}"
    fi

    # Check state file
    if [ -f /persistent/deck_state.json ]; then
        echo -e "${GREEN}   ✅ Game state file exists${NC}"
    else
        echo -e "${YELLOW}   ⚠️  Game state will be created on first use${NC}"
    fi

    # Check user
    if id "stranger" >/dev/null 2>&1; then
        echo -e "${GREEN}   ✅ User 'stranger' exists${NC}"
    else
        echo -e "${RED}   ❌ User 'stranger' not found${NC}"
    fi

    # Check BYTE
    if command -v byte >/dev/null 2>&1; then
        echo -e "${GREEN}   ✅ BYTE command available${NC}"
    else
        echo -e "${RED}   ❌ BYTE command not found${NC}"
    fi
}

# Display completion message
display_completion() {
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║${NC}   ✅ DECK Adventure Installation Complete ${GREEN}║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}🎮 How to start:${NC}"
    echo "   1. Switch to stranger user:"
    echo "      $ su - stranger"
    echo ""
    echo "   2. Check your current tier:"
    echo "      $ tier"
    echo ""
    echo "   3. Ask BYTE for help:"
    echo "      $ byte \"How do I get started?\""
    echo ""
    echo "   4. View objectives:"
    echo "      $ objectives"
    echo ""
    echo -e "${CYAN}📊 Service management:${NC}"
    if [ "$INIT_SYSTEM" = "systemd" ]; then
        echo "   $ sudo systemctl status deck-daemon"
        echo "   $ sudo systemctl restart deck-daemon"
        echo "   $ sudo journalctl -u deck-daemon -f"
    elif [ "$INIT_SYSTEM" = "openrc" ]; then
        echo "   $ sudo rc-service deck-daemon status"
        echo "   $ sudo rc-service deck-daemon restart"
        echo "   $ sudo cat /var/log/deck/daemon.log"
    fi
    echo ""
    echo -e "${CYAN}📝 Logs:${NC}"
    echo "   $ tail -f /var/log/deck/daemon.log"
    echo ""
    echo -e "${YELLOW}⚠️  Remember to configure LM Studio on port 11433${NC}"
    echo ""
}

# Main installation flow
main() {
    detect_os
    detect_init_system
    detect_package_manager
    display_system_info

    echo -e "${YELLOW}⚠️  This will install DECK Adventure on your system${NC}"
    echo -n "Continue? (y/N): "
    read -r response
    if [[ ! "$response" =~ ^[Yy]$ ]]; then
        echo "Installation cancelled"
        exit 0
    fi

    echo ""
    install_dependencies
    install_python_packages
    install_aichat
    create_user
    create_directories
    deploy_files
    install_zsh_plugins
    setup_daemon_service
    verify_installation
    display_completion
}

# Run main function
main
