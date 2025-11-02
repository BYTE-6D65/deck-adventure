# DECK Adventure - Production Deployment

**Educational RHCSA Training System with AI Assistance**

Version: 1.0.0
Status: Production Ready ✅

---

## Quick Start

```bash
# 1. Download and extract
tar xzf deck-adventure.tar.gz
cd deck-adventure

# 2. Install (requires root)
sudo bash install.sh

# 3. Start playing
su - stranger
byte "How do I get started?"
```

---

## What is DECK Adventure?

DECK Adventure is an interactive, gamified Linux learning environment designed to teach RHCSA (Red Hat Certified System Administrator) skills through hands-on practice with AI-guided assistance.

### Core Features

**🎮 Gamification**
- Tier-based progression (Bronze → Silver → Gold → Gold+)
- Achievement system for completing tasks
- Real-time progress tracking
- Objective-based learning

**🤖 AI Assistant (BYTE)**
- Context-aware LLM mentor
- Reads your game state and provides tier-appropriate hints
- Cryptic sysadmin personality
- Powered by local LM Studio (privacy-focused)

**📊 Progress Tracking**
- Filesystem daemon watches your actions
- Tracks files created, modified, permissions changed
- Unlocks achievements automatically
- Persists state across sessions

**🐚 Custom ZSH Environment**
- DECK-themed prompt with tier badge
- Built-in aliases (`objectives`, `hint`, `tier`, `progress`)
- Auto-suggestions and syntax highlighting
- Git branch display

---

## System Support

| Distribution | Init System | Status | Best For |
|--------------|-------------|--------|----------|
| Alpine Linux | OpenRC | ✅ Tested | Minimalism, OpenRC learning |
| Ubuntu/Debian | systemd | ✅ Tested | Beginners, most common |
| RHEL/Rocky/Alma | systemd | ✅ Tested | RHCSA exam prep |
| Fedora | systemd | ✅ Compatible | Latest packages |
| Arch Linux | systemd | ✅ Compatible | Advanced users |

---

## Architecture

```
┌─────────────────────────────────────────┐
│  DECK Adventure System                  │
├─────────────────────────────────────────┤
│                                         │
│  ┌─────────────┐    ┌──────────────┐   │
│  │   Player    │───→│  ZSH Shell   │   │
│  │  (stranger) │    │  (DECK UI)   │   │
│  └─────────────┘    └──────────────┘   │
│         │                    │          │
│         ├────── Files ───────┤          │
│         │                    │          │
│         ↓                    ↓          │
│  ┌─────────────────────────────────┐   │
│  │    DECK Daemon (inotify)        │   │
│  │  - Watches filesystem events    │   │
│  │  - Updates game state           │   │
│  │  - Unlocks achievements         │   │
│  │  - Sends notifications          │   │
│  └─────────────────────────────────┘   │
│         ↓                                │
│  ┌─────────────────────────────────┐   │
│  │  /persistent/deck_state.json    │   │
│  │  - Player tier                  │   │
│  │  - Current objective            │   │
│  │  - Achievements                 │   │
│  │  - Stats (files, perms, etc)   │   │
│  └─────────────────────────────────┘   │
│         ↑                                │
│  ┌─────────────────────────────────┐   │
│  │    BYTE Wrapper (byte)          │   │
│  │  - Injects game state           │   │
│  │  - Calls aichat with context    │   │
│  └─────────────────────────────────┘   │
│         ↓                                │
│  ┌─────────────────────────────────┐   │
│  │    aichat → LM Studio           │   │
│  │  - Sends prompt with context    │   │
│  │  - Returns tier-aware response  │   │
│  └─────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

---

## File Structure

```
deck-adventure/
├── install.sh                  # Master installer
├── uninstall.sh               # Complete removal
├── README_PRODUCTION.md       # This file
├── VM_DEPLOYMENT.md          # Detailed VM setup guide
│
├── bin/
│   ├── deck-daemon.py        # Main filesystem watcher
│   └── byte-wrapper.py       # BYTE LLM wrapper
│
├── config/
│   ├── zshrc                 # Custom ZSH configuration
│   ├── aichat_config.yaml    # LM Studio connection
│   └── byte_role.md          # BYTE personality definition
│
├── setup/
│   ├── deck-daemon.service   # systemd unit file
│   ├── deck-daemon.openrc    # OpenRC init script
│   └── install_zsh_plugins.sh # ZSH plugin installer
│
└── content/                  # Game content (optional)
    ├── note.txt              # Welcome message
    └── tutorials/            # Tutorial files
```

---

## Requirements

### Minimum
- **CPU:** 1 core
- **RAM:** 512 MB
- **Disk:** 2 GB
- **OS:** Any Linux with Python 3.8+
- **Network:** Internet (for installation)

### Recommended
- **CPU:** 2+ cores
- **RAM:** 2 GB
- **Disk:** 10 GB
- **OS:** Ubuntu 24.04 or Alpine 3.20
- **Network:** Access to LM Studio server

### LM Studio (for BYTE)
- **Host:** Any machine with LM Studio running
- **Port:** 11433 (default)
- **Model:** qwen3-vl-8b or compatible (8B+ parameters)

---

## Installation

### Automated Install

```bash
# Download package
wget https://github.com/yourusername/deck-adventure/archive/v1.0.0.tar.gz
tar xzf v1.0.0.tar.gz
cd deck-adventure-1.0.0

# Run installer
sudo bash install.sh
```

The installer will:
1. ✅ Detect your OS and init system
2. ✅ Install all dependencies
3. ✅ Create `stranger` user with ZSH
4. ✅ Deploy DECK daemon and BYTE
5. ✅ Configure systemd/OpenRC service
6. ✅ Start the daemon automatically

### Manual Install (Advanced)

If you prefer manual control:

```bash
# 1. Install dependencies
# Alpine:
apk add python3 py3-pip zsh git curl wget jq

# Ubuntu:
apt install python3 python3-pip zsh git curl wget jq

# 2. Install Python packages
pip3 install inotify-simple

# 3. Install aichat
wget https://github.com/sigoden/aichat/releases/download/v0.22.0/aichat-v0.22.0-x86_64-unknown-linux-gnu.tar.gz
tar xzf aichat-v0.22.0-x86_64-unknown-linux-gnu.tar.gz
sudo mv aichat /usr/local/bin/

# 4. Create user
sudo useradd -m -s /bin/zsh stranger

# 5. Deploy files
sudo cp bin/deck-daemon.py /usr/local/bin/deck-daemon
sudo cp bin/byte-wrapper.py /usr/local/bin/byte
sudo chmod +x /usr/local/bin/deck-daemon /usr/local/bin/byte

# 6. Copy configs
sudo mkdir -p /home/stranger/.config/aichat/roles
sudo cp config/zshrc /home/stranger/.zshrc
sudo cp config/aichat_config.yaml /home/stranger/.config/aichat/config.yaml
sudo cp config/byte_role.md /home/stranger/.config/aichat/roles/byte.md

# 7. Install ZSH plugins
sudo su - stranger
bash setup/install_zsh_plugins.sh
exit

# 8. Install service
sudo cp setup/deck-daemon.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now deck-daemon
```

---

## Usage

### First Login

```bash
# Switch to stranger user
su - stranger

# You'll see the welcome screen:
╔════════════════════════════════════════════╗
║   DECK Adventure - RHCSA Training        ║
║   Type 'objectives' to see current tasks ║
║   Type 'byte help' for assistance        ║
╚════════════════════════════════════════════╝

Current Tier: BRONZE

[BRONZE] stranger@deck:~->
```

### Built-in Commands

```bash
# Game commands (aliases in .zshrc)
objectives          # Show current objectives
hint                # Get a hint from BYTE
tier                # Show current tier
progress            # View full game state (JSON)
achievements        # List unlocked achievements
stats               # View player statistics

# BYTE (AI assistant)
byte "question"     # Ask BYTE anything
byte "How do I list files?"
byte "I need help with permissions"
```

### Example Session

```bash
[BRONZE] stranger@deck:~-> objectives
Current Objective: explore_filesystem
- Navigate the filesystem
- Learn basic commands
- Create your first backup

[BRONZE] stranger@deck:~-> ls
note.txt  tutorials/

[BRONZE] stranger@deck:~-> cat note.txt
Welcome to DECK Adventure!
...

[BRONZE] stranger@deck:~-> byte "How do I create a backup?"
Use `cp` to copy files.
Try: cp filename filename.backup
Then check with: ls -l
- BYTE

[BRONZE] stranger@deck:~-> cp note.txt note.txt.backup
# Wait a few seconds...

═══ NOTIFICATION ═══
   Created your first backup file
═══════════════════

[BRONZE] stranger@deck:~-> achievements
[
  {
    "id": "first_backup",
    "title": "File Guardian",
    "description": "Created your first backup file"
  }
]
```

---

## Configuration

### LM Studio Connection

Edit BYTE configuration:

```bash
nano ~/.config/aichat/config.yaml
```

Update the API base URL:

```yaml
clients:
  - type: openai-compatible
    name: lmstudio
    api_base: http://YOUR_LM_STUDIO_IP:11433/v1
    models:
      - name: qwen/qwen3-vl-8b
        max_input_tokens: 4096
```

**Finding your LM Studio IP:**
- Same machine: `http://localhost:11433/v1`
- Host from VM: `http://192.168.X.X:11433/v1` (use `ifconfig` or `ip addr`)
- Remote server: `http://server.local:11433/v1`

### Daemon Configuration

**Change watch interval:**

systemd: Edit `/etc/systemd/system/deck-daemon.service`
```ini
ExecStart=/usr/local/bin/deck-daemon --watch /home/stranger --interval 1
```

OpenRC: Edit `/etc/init.d/deck-daemon`
```bash
command_args="--watch /home/stranger --interval 1"
```

**View logs:**
```bash
# systemd
sudo journalctl -u deck-daemon -f
tail -f /var/log/deck/daemon.log

# OpenRC
tail -f /var/log/deck/daemon.log
```

---

## Troubleshooting

### Daemon Not Running

```bash
# Check status
sudo systemctl status deck-daemon  # systemd
sudo rc-service deck-daemon status # OpenRC

# View logs
tail -50 /var/log/deck/daemon.log

# Restart
sudo systemctl restart deck-daemon
```

### BYTE Not Responding

```bash
# Test LM Studio connection
curl http://YOUR_LM_STUDIO_IP:11433/v1/models

# Test aichat directly
aichat --model lmstudio:qwen/qwen3-vl-8b "test"

# Check config
cat ~/.config/aichat/config.yaml
```

### State File Corruption

```bash
# Backup current state
sudo cp /persistent/deck_state.json /tmp/deck_state_backup.json

# Reset (daemon will recreate)
sudo rm /persistent/deck_state.json
sudo systemctl restart deck-daemon
```

See `VM_DEPLOYMENT.md` for comprehensive troubleshooting.

---

## Uninstallation

```bash
cd deck-adventure
sudo bash uninstall.sh
```

Removes:
- DECK daemon service
- All binaries (`deck-daemon`, `byte`, optionally `aichat`)
- `stranger` user and home directory
- `/persistent/` directory
- `/var/log/deck/` directory

---

## Educational Use

### For Instructors

**Deploy to students:**
1. Create VM template with DECK installed
2. Clone VM for each student
3. Students login as `stranger`
4. Track progress via `/persistent/deck_state.json`

**Custom curriculum:**
1. Add objectives to daemon code
2. Create tutorial files in `/home/stranger/tutorials/`
3. Adjust achievement triggers
4. Customize BYTE personality in `byte_role.md`

### For Students

**Self-study:**
1. Install on personal VM
2. Follow objectives
3. Ask BYTE for hints
4. Progress at your own pace

**Lab exercises:**
1. Complete Bronze tier (file operations)
2. Unlock Silver tier (process management)
3. Master Gold tier (storage, networking)
4. Achieve Gold+ (advanced topics)

---

## Development

### Adding Custom Achievements

Edit `bin/deck-daemon.py`:

```python
def check_custom_trigger(self, path: Path):
    """Check for custom achievement"""
    if not any(a["id"] == "custom_achievement" for a in self.state["achievements"]):
        self.unlock_achievement(
            achievement_id="custom_achievement",
            title="Custom Achievement",
            description="Description here"
        )
```

### Customizing BYTE Personality

Edit `config/byte_role.md`:

```markdown
# BYTE - System Ghost

You are BYTE, a cryptic but helpful sysadmin mentor...
```

### Building Custom Content

Add files to `content/` directory before installation:

```
content/
├── welcome.txt
├── tutorials/
│   ├── lesson1.txt
│   └── lesson2.txt
└── challenges/
    └── challenge1.md
```

---

## License

[Your License Here]

## Support

- **Documentation:** See `VM_DEPLOYMENT.md` for detailed guides
- **Issues:** Report bugs to [your repo]
- **Community:** [Discord/Forum link]

---

## Changelog

### v1.0.0 (2025-11-01)
- ✅ Initial production release
- ✅ Multi-distro support (Alpine, Ubuntu, RHEL)
- ✅ Automated installer
- ✅ systemd + OpenRC support
- ✅ Full logging infrastructure
- ✅ Permission tracking
- ✅ BYTE AI integration
- ✅ ZSH plugin system
- ✅ Comprehensive documentation

---

**Ready to learn Linux? Start your DECK Adventure today! 🎓🚀**
