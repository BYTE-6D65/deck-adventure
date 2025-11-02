# DECK Adventure

**Educational RHCSA Training System with AI-Powered Mentorship**

An interactive, gamified Linux learning environment that teaches Red Hat Certified System Administrator (RHCSA) skills through hands-on practice with context-aware AI guidance.

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/python-3.8+-blue.svg)](https://www.python.org/downloads/)
[![Platform](https://img.shields.io/badge/platform-linux-lightgrey.svg)](https://www.linux.org/)

---

## What is DECK Adventure?

DECK Adventure transforms Linux system administration learning into an interactive experience where:

- 🎮 **Real actions = Real progress** - Every command you run, file you create, and permission you change is tracked
- 🤖 **AI mentor (BYTE)** - Context-aware assistant that knows your skill level and current objectives
- 🏆 **Achievement system** - Unlock achievements as you master skills
- 📈 **Tier progression** - Bronze → Silver → Gold → Gold+
- 🐚 **Custom environment** - ZSH shell themed for learning with real-time feedback

**No simulations. No sandboxes. Real Linux, real commands, real learning.**

---

## Features

### 🎯 Gamification
- **Tier-based progression** system (Bronze/Silver/Gold/Gold+)
- **Achievement unlocking** for completing tasks
- **Real-time progress tracking** via filesystem daemon
- **Objective-based learning** path

### 🤖 AI Assistant (BYTE)
- Context-aware LLM mentor powered by local LM Studio
- Reads your game state and provides tier-appropriate guidance
- Cryptic sysadmin personality (helpful but makes you think)
- Privacy-focused (runs locally, not cloud-based)

### 📊 Progress Tracking
- Daemon watches filesystem events (inotify)
- Tracks files created, modified, permissions changed
- Persists state across sessions
- No manual logging required

### 🐚 Custom Shell Environment
- DECK-themed ZSH prompt with tier badge
- Built-in aliases (`objectives`, `hint`, `tier`, `progress`)
- Auto-suggestions and syntax highlighting
- Git branch display

---

## Architecture

```
┌─────────────────────────────────────────┐
│  Player (stranger user)                 │
│  ├─ ZSH Shell (DECK-themed)             │
│  ├─ Works in ~/                         │
│  └─ Completes objectives                │
└────────────┬────────────────────────────┘
             │
             ↓
┌─────────────────────────────────────────┐
│  DECK Daemon (filesystem watcher)       │
│  ├─ Monitors file operations (inotify)  │
│  ├─ Detects achievements                │
│  ├─ Updates game state                  │
│  └─ Sends notifications                 │
└────────────┬────────────────────────────┘
             │
             ↓
┌─────────────────────────────────────────┐
│  /persistent/deck_state.json            │
│  ├─ Player tier & objective             │
│  ├─ Achievements unlocked               │
│  ├─ Stats (files, permissions, etc)    │
│  └─ Event log                           │
└────────────┬────────────────────────────┘
             │
             ↑
┌─────────────────────────────────────────┐
│  BYTE (AI wrapper)                      │
│  ├─ Reads game state                    │
│  ├─ Injects context into prompts        │
│  └─ Calls aichat → LM Studio            │
└─────────────────────────────────────────┘
```

---

## Quick Start

### Installation (Automated)

```bash
# Download release
wget https://github.com/yourusername/deck-adventure/releases/download/v1.0.0/deck-adventure-v1.0.0.tar.gz
tar xzf deck-adventure-v1.0.0.tar.gz
cd deck-adventure-v1.0.0

# Install (requires root)
sudo bash install.sh

# Start playing
su - stranger
byte "How do I get started?"
```

### First Steps

```bash
# Check your tier
tier

# View objectives
objectives

# Ask BYTE for help
byte "What should I do first?"

# Complete your first task
ls
cat note.txt
cp note.txt note.txt.backup  # Achievement unlocked!
```

---

## System Support

| Distribution | Init System | Status | Best For |
|--------------|-------------|--------|----------|
| **Alpine Linux** | OpenRC | ✅ Tested | Minimalism, OpenRC learning |
| **Ubuntu/Debian** | systemd | ✅ Tested | Beginners, most common |
| **RHEL/Rocky/Alma** | systemd | ✅ Tested | RHCSA exam prep |
| **Fedora** | systemd | ✅ Compatible | Latest packages |
| **Arch Linux** | systemd | ✅ Compatible | Advanced users |

**Requirements:**
- Linux with kernel 3.8+ (for inotify)
- Python 3.8+
- 512 MB RAM minimum (2 GB recommended)
- 2 GB disk space

---

## Components

### Core Daemon (`bin/deck-daemon.py`)
- Real-time filesystem monitoring (inotify)
- Achievement detection engine
- JSON state persistence
- Notification system

### BYTE AI Wrapper (`bin/byte-wrapper.py`)
- Game state injection into LLM prompts
- Context-aware response generation
- Tier-appropriate guidance

### ZSH Environment (`config/zshrc`)
- Custom DECK-themed prompt
- Plugin support (autosuggestions, syntax-highlighting)
- Built-in game aliases
- Notification display

### Service Configuration
- `setup/deck-daemon.service` - systemd unit file
- `setup/deck-daemon.openrc` - OpenRC init script
- Logging to journald + `/var/log/deck/daemon.log`

---

## Development Setup

### Clone Repository

```bash
git clone https://github.com/yourusername/deck-adventure.git
cd deck-adventure
```

### Directory Structure

```
deck-adventure/
├── bin/                    # Core executables
│   ├── deck-daemon.py      # Main filesystem watcher
│   └── byte-wrapper.py     # BYTE AI wrapper
│
├── config/                 # Configuration files
│   ├── zshrc               # Custom ZSH config
│   ├── aichat_config.yaml  # LLM connection
│   └── byte_role.md        # BYTE personality
│
├── setup/                  # Installation scripts
│   ├── deck-daemon.service # systemd unit
│   ├── deck-daemon.openrc  # OpenRC init
│   └── install_zsh_plugins.sh
│
├── content/                # Game content
│   ├── note.txt            # Welcome message
│   └── tutorials/          # Tutorial files
│
├── install.sh              # Automated installer
├── uninstall.sh           # Clean removal
└── build_package.sh       # Distribution packager
```

### Build Package

```bash
bash build_package.sh 1.0.0
# Creates: ../releases/deck-adventure-v1.0.0.tar.gz
```

### Testing

See `TESTING_CHECKLIST.md` for comprehensive testing procedures.

```bash
# Quick test on VM
sudo bash install.sh
su - stranger
./test_plugins.sh
```

---

## Documentation

- **[README_PRODUCTION.md](README_PRODUCTION.md)** - Production deployment guide
- **[VM_DEPLOYMENT.md](VM_DEPLOYMENT.md)** - Detailed VM setup (22 pages)
- **[TESTING_CHECKLIST.md](TESTING_CHECKLIST.md)** - Testing procedures
- **[TRANSITION_TO_VM.md](TRANSITION_TO_VM.md)** - Container to VM transition notes

---

## Educational Content

### Current Achievements

1. **File Guardian** - Create your first backup file
2. **Script Architect** - Write your first shell script
3. **Permission Guardian** - Set secure file permissions

### Progression Tiers

**Bronze Tier** (Current)
- Filesystem navigation
- File operations
- Basic permissions
- Text manipulation

**Silver Tier** (Planned)
- Process management
- Service configuration
- Package management
- User administration

**Gold Tier** (Planned)
- Storage management
- Network configuration
- Log analysis
- Troubleshooting

**Gold+ Tier** (Planned)
- Automation
- Containers
- Performance tuning
- Security hardening

---

## Configuration

### LM Studio Setup (for BYTE)

1. **Install LM Studio** on an accessible host
2. **Load a model** (qwen3-vl-8b recommended, 8B+ parameters)
3. **Start server** on port 11433
4. **Configure BYTE:**

```bash
# Edit config
nano ~/.config/aichat/config.yaml

# Update API endpoint
api_base: http://YOUR_LM_STUDIO_IP:11433/v1
```

**Without LM Studio:** Game still works, but BYTE commands won't respond.

---

## Contributing

Contributions welcome! Areas of interest:

- **Educational content** - More objectives, tutorials, challenges
- **Achievement triggers** - New scenarios to detect and reward
- **BYTE personality** - Improve teaching effectiveness
- **Distribution support** - Test on more distros
- **Documentation** - Improve clarity, add examples

### Development Process

1. Fork the repository
2. Create feature branch (`git checkout -b feature/new-achievement`)
3. Test on at least 2 distributions
4. Update documentation
5. Submit pull request

---

## License

[Choose License - MIT recommended for educational projects]

---

## Credits

**Concept & Development:** [Your Name]

**Inspiration:**
- Red Hat Certified System Administrator (RHCSA) curriculum
- Capture The Flag (CTF) challenges
- Interactive fiction games
- Linux From Scratch

**Technologies:**
- Python 3 + inotify
- ZSH shell
- [aichat](https://github.com/sigoden/aichat) by sigoden
- LM Studio for local LLM hosting

---

## Support

- **Issues:** Report bugs via [GitHub Issues](https://github.com/yourusername/deck-adventure/issues)
- **Discussions:** Questions and ideas in [GitHub Discussions](https://github.com/yourusername/deck-adventure/discussions)
- **Documentation:** See `docs/` directory

---

## Roadmap

**v1.0 (Current)**
- ✅ Core daemon with file tracking
- ✅ Permission change detection
- ✅ BYTE AI integration
- ✅ Multi-distro installer
- ✅ systemd + OpenRC support

**v1.1 (Next)**
- [ ] Bronze tier curriculum (10+ objectives)
- [ ] Additional achievements
- [ ] Tutorial content
- [ ] Progress export

**v1.2 (Future)**
- [ ] Silver tier (process management)
- [ ] Service tracking
- [ ] Log analysis challenges

**v2.0 (Long-term)**
- [ ] Gold tier (storage, networking)
- [ ] Multi-user support
- [ ] Admin dashboard
- [ ] Progress sharing

---

## FAQ

**Q: Do I need an internet connection to use DECK Adventure?**
A: Only for initial installation. After that, it works completely offline (BYTE requires local LM Studio).

**Q: Can I use this for RHCSA exam prep?**
A: Yes! Especially on RHEL/Rocky Linux with systemd. It teaches real system administration skills.

**Q: Does this work in Docker/containers?**
A: It works but init systems (systemd/OpenRC) won't run. VMs are recommended for full functionality.

**Q: How do I reset my progress?**
A: `sudo rm /persistent/deck_state.json && sudo systemctl restart deck-daemon`

**Q: Can multiple students use the same VM?**
A: Currently designed for single-user. Multi-user support planned for v1.2.

---

**Ready to level up your Linux skills? Install DECK Adventure and start your journey!** 🚀🐧
