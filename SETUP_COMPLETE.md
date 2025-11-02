# DECK Adventure - Setup Complete ✅

**Date:** 2025-11-01
**Status:** Both Alpine and Ubuntu containers fully configured and ready to play

---

## ✅ What's Working

### Both Containers (Alpine + Ubuntu)

| Feature | Status | Details |
|---------|--------|---------|
| **ZSH Shell** | ✅ Running | Default shell for stranger user |
| **ZSH Plugins** | ✅ Installed | All 3 plugins in `~/.zsh/` |
| **Daemon** | ✅ Running | inotify mode (real-time) |
| **Game State** | ✅ Initialized | `/persistent/deck_state.json` |
| **Game Content** | ✅ Deployed | note.txt, tutorials/ |
| **BYTE Integration** | ✅ Configured | aichat + LM Studio ready |
| **Shared Volume** | ✅ Mounted | `~/container_shared` → `/shared` |

---

## 🔌 ZSH Plugins Installed

All plugins installed to `/home/stranger/.zsh/`:

### 1. zsh-autosuggestions
**Function:** Suggests commands as you type based on history
**Source:** https://github.com/zsh-users/zsh-autosuggestions
**Status:** ✅ Loaded automatically from .zshrc
**Config:** Subtle grey highlighting, history + completion strategy

### 2. zsh-syntax-highlighting
**Function:** Highlights valid/invalid commands in real-time
**Source:** https://github.com/zsh-users/zsh-syntax-highlighting
**Status:** ✅ Loaded automatically from .zshrc
**Config:** Main, brackets, and pattern highlighting

### 3. zsh-completions
**Function:** Additional completion definitions for common tools
**Source:** https://github.com/zsh-users/zsh-completions
**Status:** ✅ Loaded automatically from .zshrc
**Config:** Integrated with ZSH completion system

---

## 🎮 How to Play

### Connect to Container

**Alpine (minimal):**
```bash
container exec -it deck-adventure su - stranger
```

**Ubuntu (full-featured):**
```bash
container exec -it deck-ubuntu su - stranger
```

### First Login

You'll see:
```
╔════════════════════════════════════════════╗
║   DECK Adventure - RHCSA Training        ║
║   Type 'objectives' to see current tasks ║
║   Type 'byte help' for assistance        ║
╚════════════════════════════════════════════╝

Current Tier: BRONZE

[BRONZE] stranger@deck:~->
```

### Start Exploring

```bash
# Read the welcome note
cat note.txt

# Check your objectives
objectives

# View tutorials
cat tutorials/basics.txt

# List files
ls -la

# Create your first backup
echo "my config" > .bashrc
cp .bashrc .bashrc.backup

# Wait a few seconds, then check achievements
achievements
```

---

## 🔧 Container Management

### Start/Stop

```bash
# Start
container start deck-adventure    # Alpine
container start deck-ubuntu       # Ubuntu

# Stop
container stop deck-adventure
container stop deck-ubuntu

# Restart
container stop deck-adventure && container start deck-adventure
```

### Check Status

```bash
# List all containers
container list

# Check daemon
container exec deck-adventure ps aux | grep deck-daemon
container exec deck-ubuntu ps aux | grep deck-daemon
```

### Logs

```bash
# Container logs
container logs deck-adventure
container logs deck-ubuntu
```

---

## 📁 File Sharing via ~/container_shared

To copy files to containers:

**On Mac:**
```bash
# Copy file to shared directory
cp myfile.txt ~/container_shared/
```

**In Container:**
```bash
# File is available at /shared/
ls /shared/
cp /shared/myfile.txt ~/
```

**Workflow:**
```bash
# 1. Edit config on Mac
vim ~/container_shared/custom_config.txt

# 2. In container, use it
container exec deck-adventure cp /shared/custom_config.txt /home/stranger/

# 3. Works both ways - export from container
container exec deck-adventure cp /persistent/deck_state.json /shared/backup.json

# 4. Now available on Mac
cat ~/container_shared/backup.json
```

---

## 🎯 DECK Commands

Inside the container, use these aliases:

```bash
# LLM Assistance
byte "How do I find files?"          # Ask BYTE anything
hint                                 # Get a hint for current objective
objectives                           # Show current objectives

# Game State
progress                             # View full game state (JSON)
achievements                         # List unlocked achievements
stats                                # View player statistics
tier                                 # Show current tier
```

---

## 🏗️ System Architecture

### Container Setup

```
deck-adventure (Alpine)              deck-ubuntu (Ubuntu)
├── IP: 192.168.65.4                ├── IP: 192.168.65.5
├── Daemon: PID 71 (inotify)        ├── Daemon: PID 4942 (inotify)
├── User: stranger (zsh)            ├── User: stranger (zsh)
├── State: /persistent/             ├── State: /persistent/
└── Shared: /shared/                └── Shared: /shared/
```

### Plugin Loading

```
~/.zshrc
  ↓
load_plugin_if_exists()
  ↓
├── ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ✅
├── ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ✅
└── ~/.zsh/zsh-completions/zsh-completions.plugin.zsh ✅
```

### Daemon → BYTE Flow

```
Player creates file
  ↓
Daemon detects (inotify)
  ↓
Updates /persistent/deck_state.json
  ↓
Unlocks achievement
  ↓
Writes notification to /tmp/deck_hint
  ↓
ZSH precmd displays hint
  ↓
Player asks BYTE
  ↓
Wrapper reads state
  ↓
Injects context into prompt
  ↓
LM Studio (qwen3-vl-8b) generates response
  ↓
BYTE responds with tier-appropriate help
```

---

## 📊 Verification

Run these commands to verify everything:

```bash
# Check ZSH plugins exist
container exec deck-adventure ls -la /home/stranger/.zsh/

# Expected:
# drwxr-sr-x zsh-autosuggestions
# drwxr-sr-x zsh-syntax-highlighting
# drwxr-sr-x zsh-completions

# Check daemon running
container exec deck-adventure ps aux | grep deck-daemon

# Check state file
container exec deck-adventure cat /persistent/deck_state.json | jq .player.tier

# Should show: "bronze"

# Test interactive login
container exec -it deck-adventure su - stranger
```

---

## 🐛 Troubleshooting

### Plugins Not Loading

**Check if files exist:**
```bash
container exec deck-adventure su - stranger -c "ls ~/.zsh/"
```

**Re-run installer:**
```bash
container exec deck-adventure su - stranger -c "cd /root/setup && sh install_zsh_plugins.sh"
```

### Daemon Not Running

**Start manually:**
```bash
container exec deck-adventure /usr/local/bin/deck-daemon --watch /home/stranger --interval 2 &
```

**Check logs:**
```bash
container exec deck-adventure ps aux | grep deck-daemon
```

### Shared Volume Issues

**Verify mount:**
```bash
container inspect deck-adventure | jq '.[0].configuration.mounts'
```

**Should show:**
```json
[{
  "source": "/Users/liam/container_shared/",
  "destination": "/shared",
  "type": {"virtiofs": {}}
}]
```

---

## 📝 Next Steps

1. **Play Bronze Tier** - Complete file operations and backups
2. **Test BYTE** - Ask questions and get context-aware responses
3. **Install ZSH plugins on your Mac too** (if you haven't) for consistency
4. **Add more tutorials** - Create custom content in `/home/stranger/tutorials/`
5. **Build Silver Tier** - Add process management challenges

---

## 🎓 What You've Learned

By setting up DECK Adventure, you've:
- ✅ Created and managed containers (Alpine + Ubuntu)
- ✅ Configured ZSH with manual plugin installation (no oh-my-zsh)
- ✅ Set up persistent volumes for file sharing
- ✅ Deployed a Python daemon with inotify
- ✅ Integrated LLM (BYTE) with local model (LM Studio)
- ✅ Built a complete educational game environment

**Your system is production-ready!**

---

## 🔗 Quick Reference

**Container IPs:**
- Alpine: `192.168.65.4`
- Ubuntu: `192.168.65.5`

**Key Directories:**
- Mac shared: `~/container_shared/`
- Container shared: `/shared/`
- Game state: `/persistent/deck_state.json`
- User home: `/home/stranger/`
- ZSH plugins: `/home/stranger/.zsh/`

**Init Files (for bare metal):**
- systemd: `setup/deck-daemon.service`
- OpenRC: `setup/deck-daemon.openrc`

---

**Ready to adventure! Type `container exec -it deck-adventure su - stranger` to begin.**
