#!/bin/bash
# === DECK Adventure - Package Builder ===
# Creates distributable tarball for VM deployment

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="${1:-1.0.0}"
PACKAGE_NAME="deck-adventure-v${VERSION}"
OUTPUT_DIR="${SCRIPT_DIR}/../releases"
TEMP_DIR="/tmp/${PACKAGE_NAME}"

echo "╔════════════════════════════════════════════╗"
echo "║   DECK Adventure - Package Builder         ║"
echo "╚════════════════════════════════════════════╝"
echo ""
echo "Version: $VERSION"
echo "Output: ${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz"
echo ""

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Clean up temp directory if exists
rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"

echo "📦 Preparing package structure..."

# Copy files
cp -r "$SCRIPT_DIR/bin" "$TEMP_DIR/"
cp -r "$SCRIPT_DIR/config" "$TEMP_DIR/"
cp -r "$SCRIPT_DIR/setup" "$TEMP_DIR/"
cp "$SCRIPT_DIR/install.sh" "$TEMP_DIR/"
cp "$SCRIPT_DIR/uninstall.sh" "$TEMP_DIR/"

# Copy documentation
cp "$SCRIPT_DIR/README_PRODUCTION.md" "$TEMP_DIR/README.md"
cp "$SCRIPT_DIR/VM_DEPLOYMENT.md" "$TEMP_DIR/"
cp "$SCRIPT_DIR/TESTING_CHECKLIST.md" "$TEMP_DIR/"

# Create content directory (for game content)
mkdir -p "$TEMP_DIR/content"

# Copy content if exists
if [ -d "$SCRIPT_DIR/content" ]; then
    cp -r "$SCRIPT_DIR/content/"* "$TEMP_DIR/content/" 2>/dev/null || true
else
    # Create sample content
    cat > "$TEMP_DIR/content/note.txt" << 'EOF'
╔════════════════════════════════════════════╗
║   Welcome to DECK Adventure!               ║
║   RHCSA Training System                    ║
╚════════════════════════════════════════════╝

You are logged in as 'stranger' - a new user in this system.
Your mission: Learn Linux administration through hands-on practice.

GETTING STARTED:
----------------
1. Type 'objectives' to see your current goals
2. Type 'byte help' to ask the AI assistant
3. Type 'ls' to see what files are here
4. Explore the tutorials/ directory

The system is watching. Every command you run, every file you create,
every permission you change - it's all being tracked.

Complete objectives. Unlock achievements. Level up your tier.

Your journey begins now.

- BYTE
EOF

    mkdir -p "$TEMP_DIR/content/tutorials"
    cat > "$TEMP_DIR/content/tutorials/basics.txt" << 'EOF'
Linux Basics - Bronze Tier Tutorial
====================================

FILE NAVIGATION:
----------------
pwd             Show current directory
ls              List files
ls -la          List all files with details
cd <dir>        Change directory
cd ..           Go up one directory
cd ~            Go to home directory

FILE OPERATIONS:
----------------
cat <file>      Display file contents
less <file>     Page through file
head <file>     Show first 10 lines
tail <file>     Show last 10 lines
cp <src> <dst>  Copy file
mv <src> <dst>  Move/rename file
rm <file>       Delete file
mkdir <dir>     Create directory

FILE PERMISSIONS:
-----------------
chmod 755 <file>    rwxr-xr-x (executable)
chmod 644 <file>    rw-r--r-- (data file)
chmod 600 <file>    rw------- (private)
chown user:group    Change ownership

Try creating your first backup:
$ cp note.txt note.txt.backup

Then check permissions:
$ ls -la note.txt*

Ask BYTE if you get stuck:
$ byte "How do I change permissions?"
EOF
fi

# Create version file
echo "$VERSION" > "$TEMP_DIR/VERSION"

# Create changelog
cat > "$TEMP_DIR/CHANGELOG.md" << EOF
# DECK Adventure - Changelog

## v${VERSION} ($(date +%Y-%m-%d))

### Features
- ✅ Multi-distribution support (Alpine, Ubuntu, RHEL)
- ✅ Automated installer with OS detection
- ✅ systemd and OpenRC service support
- ✅ Full logging infrastructure
- ✅ Permission change tracking
- ✅ BYTE AI assistant integration
- ✅ ZSH plugin system
- ✅ Achievement system
- ✅ Tier-based progression

### Components
- deck-daemon: Filesystem watcher with inotify
- BYTE: Context-aware LLM mentor
- ZSH environment: Custom prompt and plugins
- Game state: JSON persistence in /persistent/
- Logging: systemd journal + file logs

### Documentation
- README.md: Production deployment guide
- VM_DEPLOYMENT.md: Detailed VM setup
- TESTING_CHECKLIST.md: Comprehensive testing guide

### Installation
\`\`\`bash
tar xzf ${PACKAGE_NAME}.tar.gz
cd ${PACKAGE_NAME}
sudo bash install.sh
\`\`\`

### Requirements
- Linux with Python 3.8+
- 512 MB RAM minimum
- 2 GB disk space
- LM Studio for BYTE (optional)

### Support
Report issues at: [your repo URL]
EOF

# Set permissions
chmod +x "$TEMP_DIR/install.sh"
chmod +x "$TEMP_DIR/uninstall.sh"
chmod +x "$TEMP_DIR/setup/"*.sh
chmod +x "$TEMP_DIR/bin/"*.py

echo "✅ Package structure prepared"
echo ""

echo "📋 Package contents:"
echo "-------------------"
cd "$TEMP_DIR"
find . -type f | sort | sed 's/^/  /'
echo ""

# Count files
file_count=$(find . -type f | wc -l | tr -d ' ')
echo "Total files: $file_count"
echo ""

# Create tarball
echo "🗜️  Creating tarball..."
cd "$(dirname "$TEMP_DIR")"
tar czf "${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz" "$(basename "$TEMP_DIR")"

# Calculate size and checksum
size=$(ls -lh "${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz" | awk '{print $5}')
checksum=$(shasum -a 256 "${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz" | awk '{print $1}')

echo "✅ Tarball created"
echo ""

# Create checksum file
echo "$checksum  ${PACKAGE_NAME}.tar.gz" > "${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz.sha256"

# Create release info
cat > "${OUTPUT_DIR}/${PACKAGE_NAME}-info.txt" << EOF
DECK Adventure - Release Package
================================

Version: ${VERSION}
Date: $(date +%Y-%m-%d)
Size: ${size}
SHA256: ${checksum}

Package Contents:
- Automated installer (install.sh)
- Uninstaller (uninstall.sh)
- DECK daemon (bin/deck-daemon.py)
- BYTE AI wrapper (bin/byte-wrapper.py)
- ZSH configuration
- systemd/OpenRC service files
- Sample game content
- Comprehensive documentation

Installation:
1. tar xzf ${PACKAGE_NAME}.tar.gz
2. cd ${PACKAGE_NAME}
3. sudo bash install.sh

Verification:
\$ shasum -a 256 -c ${PACKAGE_NAME}.tar.gz.sha256

Documentation:
- README.md - Production deployment guide
- VM_DEPLOYMENT.md - VM setup instructions
- TESTING_CHECKLIST.md - Testing procedures

Requirements:
- Linux distribution (Alpine, Ubuntu, RHEL, etc.)
- Python 3.8+
- Root/sudo access
- 512 MB RAM minimum
- 2 GB disk space

For support: [your contact/repo]
EOF

# Clean up temp
rm -rf "$TEMP_DIR"

echo "╔════════════════════════════════════════════╗"
echo "║   ✅ Package Build Complete                ║"
echo "╚════════════════════════════════════════════╝"
echo ""
echo "📦 Package: ${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz"
echo "📄 Checksum: ${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz.sha256"
echo "ℹ️  Info: ${OUTPUT_DIR}/${PACKAGE_NAME}-info.txt"
echo ""
echo "Size: $size"
echo "SHA256: ${checksum:0:16}..."
echo ""
echo "To distribute:"
echo "  1. Upload ${PACKAGE_NAME}.tar.gz to release server"
echo "  2. Include ${PACKAGE_NAME}.tar.gz.sha256 for verification"
echo "  3. Share ${PACKAGE_NAME}-info.txt with release notes"
echo ""
echo "To install:"
echo "  \$ tar xzf ${PACKAGE_NAME}.tar.gz"
echo "  \$ cd ${PACKAGE_NAME}"
echo "  \$ sudo bash install.sh"
echo ""
