#!/bin/sh
# === Manual ZSH Plugin Installer ===
# No oh-my-zsh, no bloat - just the plugins you need

set -e  # Exit on error

echo "╔════════════════════════════════════════════╗"
echo "║   ZSH Plugin Manual Installation           ║"
echo "║   (No oh-my-zsh)                           ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# Create plugin directory
ZSH_PLUGIN_DIR="$HOME/.zsh"
mkdir -p "$ZSH_PLUGIN_DIR"

# === 1. zsh-autosuggestions ===
echo "📦 Installing zsh-autosuggestions..."
if [ -d "$ZSH_PLUGIN_DIR/zsh-autosuggestions" ]; then
    echo "   ⚠️  Already exists, updating..."
    cd "$ZSH_PLUGIN_DIR/zsh-autosuggestions"
    git pull
else
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git \
        "$ZSH_PLUGIN_DIR/zsh-autosuggestions"
    echo "   ✅ Installed zsh-autosuggestions"
fi

# === 2. zsh-syntax-highlighting ===
echo ""
echo "📦 Installing zsh-syntax-highlighting..."
if [ -d "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting" ]; then
    echo "   ⚠️  Already exists, updating..."
    cd "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting"
    git pull
else
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git \
        "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting"
    echo "   ✅ Installed zsh-syntax-highlighting"
fi

# === 3. zsh-completions ===
echo ""
echo "📦 Installing zsh-completions..."
if [ -d "$ZSH_PLUGIN_DIR/zsh-completions" ]; then
    echo "   ⚠️  Already exists, updating..."
    cd "$ZSH_PLUGIN_DIR/zsh-completions"
    git pull
else
    git clone --depth=1 https://github.com/zsh-users/zsh-completions.git \
        "$ZSH_PLUGIN_DIR/zsh-completions"
    echo "   ✅ Installed zsh-completions"
fi

# Create wrapper file for zsh-completions (adds src/ to fpath)
echo ""
echo "📝 Creating zsh-completions.zsh wrapper..."
cat > "$ZSH_PLUGIN_DIR/zsh-completions/zsh-completions.zsh" << 'WRAPPER'
fpath+="${0:A:h}/src"
WRAPPER
echo "   ✅ Created zsh-completions.zsh wrapper"

# Create completions directory
mkdir -p "$ZSH_PLUGIN_DIR/completions"

echo ""
echo "╔════════════════════════════════════════════╗"
echo "║   ✅ All plugins installed successfully!   ║"
echo "╚════════════════════════════════════════════╝"
echo ""
echo "Installed to: $ZSH_PLUGIN_DIR"
echo ""
echo "Plugins:"
echo "  • zsh-autosuggestions    (suggests commands as you type)"
echo "  • zsh-syntax-highlighting (highlights valid/invalid commands)"
echo "  • zsh-completions         (additional completion definitions)"
echo ""
echo "These will be loaded automatically from your .zshrc"
