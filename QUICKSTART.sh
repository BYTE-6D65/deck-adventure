#!/bin/sh
# === DECK Adventure - Quick Start Guide ===
# Run this script for interactive setup assistance

cat << "EOF"
╔════════════════════════════════════════════════════════════╗
║                                                            ║
║   DECK ADVENTURE - RHCSA Training in a Unix Shell         ║
║                                                            ║
╚════════════════════════════════════════════════════════════╝

Welcome! This script will guide you through deploying DECK Adventure
in an Alpine Linux container.

EOF

echo "Prerequisites Check:"
echo "-------------------"
echo ""

# Check if running on Mac
if [ "$(uname)" != "Darwin" ]; then
    echo "⚠️  This script is designed for macOS with Apple's container CLI"
    echo "   You can still follow the manual steps in README.md"
    echo ""
fi

# Check for container command
if command -v container >/dev/null 2>&1; then
    echo "✅ Apple container CLI found"
else
    echo "❌ Apple container CLI not found"
    echo "   Install with: brew install container (or check Apple docs)"
    exit 1
fi

# Check for LM Studio
echo ""
echo "Checking LM Studio..."
if curl -s http://localhost:11433/v1/models >/dev/null 2>&1; then
    echo "✅ LM Studio server running on port 11433"
else
    echo "❌ LM Studio not accessible on localhost:11433"
    echo "   Please start LM Studio and load qwen/qwen3-vl-8b model"
    echo ""
    read -p "Press Enter once LM Studio is running..."
fi

echo ""
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "Ready to deploy! Here are the steps:"
echo ""
echo "STEP 1: Create Alpine Container"
echo "--------------------------------"
echo "Run:"
echo "  container create --name deck-adventure alpine"
echo "  container start deck-adventure"
echo ""

read -p "Press Enter when container is created and started..."

echo ""
echo "STEP 2: Copy Deployment Package"
echo "--------------------------------"
echo "Run:"
echo "  cd $(pwd)"
echo "  tar czf deck_deploy.tar.gz bin config setup README.md"
echo "  container cp deck_deploy.tar.gz deck-adventure:/root/"
echo "  container exec deck-adventure tar xzf /root/deck_deploy.tar.gz -C /root/"
echo ""

read -p "Press Enter when files are copied..."

echo ""
echo "STEP 3: Enter Container and Run Setup"
echo "--------------------------------------"
echo "Run:"
echo "  container exec -it deck-adventure /bin/sh"
echo ""
echo "Then inside container:"
echo "  cd /root/setup"
echo "  chmod +x *.sh"
echo "  ./container_setup.sh"
echo "  ./deploy_deck.sh"
echo ""
echo "Then switch to stranger user:"
echo "  su - stranger"
echo "  cd /root/setup"
echo "  ./install_zsh_plugins.sh"
echo "  exit"
echo ""
echo "Then start daemon:"
echo "  nohup /usr/local/bin/deck-daemon --watch /home/stranger --interval 2 &"
echo ""
echo "Finally, switch to stranger and play:"
echo "  su - stranger"
echo "  ls"
echo "  cat note.txt"
echo "  objectives"
echo ""

echo "═══════════════════════════════════════════════════════════"
echo ""
echo "📖 For detailed instructions, see README.md"
echo ""
echo "Good luck, stranger. The adventure awaits."
echo ""
