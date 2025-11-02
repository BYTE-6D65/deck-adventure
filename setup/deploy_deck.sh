#!/bin/sh
# === DECK Deployment Script ===
# Copies all configuration files and scripts to proper locations
# Run this after container_setup.sh

set -e

echo "╔════════════════════════════════════════════╗"
echo "║   DECK Adventure - Deployment              ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# Get the script directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEPLOY_ROOT="$(dirname "$SCRIPT_DIR")"

echo "📂 Deployment root: $DEPLOY_ROOT"
echo ""

# === 1. Copy executables ===
echo "📋 Copying executables..."
cp "$DEPLOY_ROOT/bin/deck-daemon.py" /usr/local/bin/deck-daemon
cp "$DEPLOY_ROOT/bin/byte-wrapper.py" /usr/local/bin/byte
chmod +x /usr/local/bin/deck-daemon
chmod +x /usr/local/bin/byte
echo "   ✅ Executables installed"
echo ""

# === 2. Copy ZSH configuration for stranger ===
echo "📋 Copying ZSH configuration..."
cp "$DEPLOY_ROOT/config/zshrc" /home/stranger/.zshrc
chown stranger:stranger /home/stranger/.zshrc
echo "   ✅ .zshrc installed"
echo ""

# === 3. Copy aichat configuration ===
echo "📋 Copying aichat configuration..."
mkdir -p /home/stranger/.config/aichat/roles
cp "$DEPLOY_ROOT/config/aichat_config.yaml" /home/stranger/.config/aichat/config.yaml
cp "$DEPLOY_ROOT/config/byte_role.md" /home/stranger/.config/aichat/roles/byte.md
chown -R stranger:stranger /home/stranger/.config
echo "   ✅ aichat configured"
echo ""

# === 4. Initialize state file ===
echo "📋 Initializing game state..."
if [ ! -f /persistent/deck_state.json ]; then
    cat > /persistent/deck_state.json <<'EOF'
{
  "player": {
    "tier": "bronze",
    "handle": "stranger",
    "current_objective": "explore_filesystem",
    "started_at": "2025-10-31T00:00:00Z"
  },
  "stats": {
    "directories_visited": [],
    "files_read": [],
    "files_created": [],
    "files_modified": [],
    "commands_used": [],
    "git_commits": 0,
    "backups_created": 0
  },
  "progression": {
    "bronze_complete": false,
    "silver_complete": false,
    "gold_complete": false,
    "current_chapter": 3,
    "labs_completed": []
  },
  "achievements": [],
  "events": []
}
EOF
    echo "   ✅ State file initialized"
else
    echo "   ⚠️  State file already exists (keeping existing)"
fi
echo ""

# === 5. Create initial content ===
echo "📋 Creating initial game content..."

# Welcome note
cat > /home/stranger/note.txt <<'EOF'
You wake up in a Unix shell.

The filesystem spreads out before you like a digital labyrinth.
This is DECK - the middleware between chaos and control.

Your first task: Explore. Learn. Master the fundamentals.

Commands to try:
  ls        - List what's here
  pwd       - Where am I?
  cd        - Navigate the filesystem
  cat       - Read files

Type 'objectives' to see your current goals.
Type 'byte help' if you need guidance from BYTE.

Welcome to DECK Adventure.
EOF

# Create tutorials directory
mkdir -p /home/stranger/tutorials

# Basic tutorial
cat > /home/stranger/tutorials/basics.txt <<'EOF'
=== DECK Adventure - Basic Commands ===

Navigation:
  pwd           Show current directory
  ls            List files
  ls -l         List with details
  ls -a         List including hidden files
  cd <dir>      Change to directory
  cd ..         Go up one level
  cd ~          Go to home directory

File Operations:
  cat <file>    Display file contents
  less <file>   View file (scroll with arrows, q to quit)
  cp <src> <dst>   Copy file
  mv <src> <dst>   Move/rename file
  rm <file>     Delete file
  mkdir <dir>   Create directory

Getting Help:
  man <cmd>     Manual page for command
  <cmd> --help  Quick help for command
  byte <question>  Ask BYTE for guidance

Your First Objective:
  Create a backup of your shell configuration file
  Hint: cp .bashrc .bashrc.backup
EOF

# Set ownership
chown -R stranger:stranger /home/stranger

echo "   ✅ Initial content created"
echo ""

# === 6. Create daemon service script ===
echo "📋 Creating daemon startup script..."
cat > /etc/init.d/deck-daemon <<'EOF'
#!/sbin/openrc-run

name="DECK Adventure Daemon"
description="Watches filesystem and tracks player progress"

command="/usr/local/bin/deck-daemon"
command_args="--watch /home/stranger --interval 2"
command_background="yes"
pidfile="/run/deck-daemon.pid"

depend() {
    need localmount
    after bootmisc
}
EOF

chmod +x /etc/init.d/deck-daemon
echo "   ✅ Daemon service created"
echo ""

echo "╔════════════════════════════════════════════╗"
echo "║   ✅ Deployment complete!                  ║"
echo "╚════════════════════════════════════════════╝"
echo ""
echo "To start the adventure:"
echo "  1. Start daemon: rc-service deck-daemon start"
echo "  2. Enable on boot: rc-update add deck-daemon"
echo "  3. Switch to stranger: su - stranger"
echo "  4. Start exploring: ls"
echo ""
echo "Or manually start daemon:"
echo "  nohup /usr/local/bin/deck-daemon --watch /home/stranger &"
echo ""
