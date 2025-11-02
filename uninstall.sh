#!/bin/bash
# === DECK Adventure - Uninstaller ===
# Removes all DECK Adventure components from the system

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}   DECK Adventure - Uninstaller            ${CYAN}║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}❌ This script must be run as root${NC}"
    echo "   Please run: sudo $0"
    exit 1
fi

# Detect init system
detect_init_system() {
    if [ -d /run/systemd/system ]; then
        INIT_SYSTEM="systemd"
    elif [ -f /sbin/openrc ]; then
        INIT_SYSTEM="openrc"
    else
        INIT_SYSTEM="unknown"
    fi
}

echo -e "${YELLOW}⚠️  This will remove DECK Adventure and all associated data${NC}"
echo -e "${RED}⚠️  This includes the 'stranger' user and /persistent directory${NC}"
echo ""
echo -n "Are you sure? (type 'yes' to confirm): "
read -r response

if [ "$response" != "yes" ]; then
    echo "Uninstallation cancelled"
    exit 0
fi

echo ""
echo -e "${CYAN}🗑️  Removing DECK Adventure...${NC}"

# Detect init system
detect_init_system

# Stop and remove daemon service
echo "Stopping daemon service..."
case $INIT_SYSTEM in
    systemd)
        systemctl stop deck-daemon 2>/dev/null || true
        systemctl disable deck-daemon 2>/dev/null || true
        rm -f /etc/systemd/system/deck-daemon.service
        systemctl daemon-reload
        ;;
    openrc)
        rc-service deck-daemon stop 2>/dev/null || true
        rc-update del deck-daemon default 2>/dev/null || true
        rm -f /etc/init.d/deck-daemon
        ;;
    *)
        pkill -9 -f deck-daemon 2>/dev/null || true
        ;;
esac
echo -e "${GREEN}   ✅ Daemon service stopped and removed${NC}"

# Remove binaries
echo "Removing binaries..."
rm -f /usr/local/bin/deck-daemon
rm -f /usr/local/bin/byte
echo -e "${GREEN}   ✅ Binaries removed${NC}"

# Remove stranger user
echo "Removing stranger user..."
if id "stranger" >/dev/null 2>&1; then
    # Kill any processes owned by stranger
    pkill -u stranger 2>/dev/null || true
    sleep 1

    # Remove user and home directory
    userdel -r stranger 2>/dev/null || deluser --remove-home stranger 2>/dev/null || true
    echo -e "${GREEN}   ✅ User 'stranger' removed${NC}"
else
    echo -e "${YELLOW}   ⚠️  User 'stranger' not found${NC}"
fi

# Remove directories
echo "Removing directories..."
rm -rf /persistent
rm -rf /var/log/deck
echo -e "${GREEN}   ✅ Directories removed${NC}"

# Optional: Remove dependencies
echo ""
echo -n "Remove installed dependencies (aichat, Python packages)? (y/N): "
read -r remove_deps

if [[ "$remove_deps" =~ ^[Yy]$ ]]; then
    echo "Removing aichat..."
    rm -f /usr/local/bin/aichat

    echo "Removing Python packages..."
    pip3 uninstall -y inotify-simple 2>/dev/null || true

    echo -e "${GREEN}   ✅ Dependencies removed${NC}"
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}   ✅ DECK Adventure Uninstalled           ${GREEN}║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
echo ""
echo "All DECK Adventure components have been removed"
echo ""
