# DECK Adventure - Deployment Package Manifest

**Version:** 1.0.0
**Date:** 2025-10-31
**Platform:** Alpine Linux (container)

---

## 📦 Package Contents

### Executables (`bin/`)

| File | Purpose | Language | Lines |
|------|---------|----------|-------|
| `deck-daemon.py` | Filesystem watcher daemon | Python 3 | ~500 |
| `byte-wrapper.py` | Context-aware LLM wrapper | Python 3 | ~80 |

**Features:**
- `deck-daemon.py`:
  - Auto-detects platform (Linux = inotify, macOS = polling)
  - Real-time filesystem watching on Linux
  - Achievement system
  - State persistence
  - Progression tracking (Bronze → Silver → Gold → Gold+)

- `byte-wrapper.py`:
  - Reads game state from daemon
  - Injects context into BYTE prompts
  - Tier-aware response routing

### Configuration Files (`config/`)

| File | Purpose | Type |
|------|---------|------|
| `zshrc` | DECK-themed ZSH configuration | Shell script |
| `aichat_config.yaml` | aichat LLM client config | YAML |
| `byte_role.md` | BYTE persona definition | Markdown |

**zshrc Features:**
- Tier badge in prompt: `[BRONZE] stranger@deck:~`
- Git branch display
- Daemon notification checking
- Plugin loading (manual, no oh-my-zsh)
- DECK-specific aliases
- Completion enhancements

**aichat Configuration:**
- Model: qwen/qwen3-vl-8b via LM Studio
- Server: localhost:11433 (host machine)
- Temperature: 0.7
- Default role: byte

**BYTE Persona:**
- Terse, technical, paranoid
- Socratic teaching method
- Tier-aware responses
- Terminal philosophy
- Signs with "- BYTE"

### Setup Scripts (`setup/`)

| Script | Purpose | Run As | Run When |
|--------|---------|--------|----------|
| `container_setup.sh` | Install system packages | root | First time |
| `install_zsh_plugins.sh` | Install ZSH plugins | stranger | After container_setup |
| `deploy_deck.sh` | Deploy DECK files | root | After container_setup |

**Installation Order:**
1. `container_setup.sh` - Sets up base system
2. `deploy_deck.sh` - Copies DECK files to proper locations
3. `install_zsh_plugins.sh` - Installs ZSH enhancements (run as stranger)

### Documentation

| File | Purpose |
|------|---------|
| `README.md` | Complete deployment guide |
| `QUICKSTART.sh` | Interactive setup assistant |
| `MANIFEST.md` | This file - package inventory |

---

## 🔧 System Requirements

### Container
- Alpine Linux (latest)
- Python 3.10+
- ZSH
- git, curl, jq
- 100MB disk space (minimum)

### Host Machine
- macOS (for Apple container CLI)
- LM Studio running on port 11433
- qwen/qwen3-vl-8b model loaded (5.78 GB)

---

## 📊 Package Statistics

**Total Files:** 11
- Executables: 2
- Config files: 3
- Setup scripts: 3
- Documentation: 3

**Total Size:** ~50 KB (excluding dependencies)

**Dependencies Installed:**
- Python packages: inotify-simple (~50 KB)
- aichat binary: ~5 MB
- ZSH plugins: ~500 KB total
  - zsh-autosuggestions
  - zsh-syntax-highlighting
  - zsh-completions

**Game Content Created:**
- Initial state file: `/persistent/deck_state.json`
- Welcome note: `/home/stranger/note.txt`
- Basic tutorial: `/home/stranger/tutorials/basics.txt`
- (More tutorials spawn during gameplay)

---

## 🎮 Game Components

### Tier System
- **Bronze:** File operations, permissions (Ch 3, 7)
- **Silver:** Processes, services, SSH (Ch 8-12)
- **Gold:** Storage, filesystems, LVM (Ch 13, RH134 7-8)
- **Gold+:** Scripting, SELinux, security (RH134 1-6, 9-12)

### Achievement System
Tracks milestones like:
- `first_backup` - Created first backup file
- `git_init` - Initialized git repository
- `first_script` - Created first script
- `bronze_complete` - Completed Bronze tier
- (Many more defined in daemon code)

### State Tracking
Monitors:
- Files created, read, modified
- Directories visited
- Commands used
- Git commits
- Backups created
- Services managed

### Progression Triggers
Example Bronze → Silver transition:
- 10+ directories visited
- 15+ files read
- 2+ backups created

---

## 🛠️ Customization Points

### Easy Modifications

**Change Tier Colors:**
Edit `config/zshrc`, line ~XX:
```zsh
DECK_TIER_BADGE="%F{cyan}[${tier:u}]%f"  # Change color
```

**Adjust BYTE's Voice:**
Edit `config/byte_role.md`

**Add Achievements:**
Edit `bin/deck-daemon.py`, method `check_file_triggers()`

**Change Progression Requirements:**
Edit `bin/deck-daemon.py`, method `check_progression_triggers()`

### Advanced Modifications

**Add New Tiers:**
1. Update state structure in `deck-daemon.py`
2. Add tier completion method
3. Create new tutorials
4. Update progression triggers

**Change LLM Model:**
1. Load different model in LM Studio
2. Update `config/aichat_config.yaml`
3. Adjust temperature if needed

**Add Custom Commands:**
1. Create new aliases in `config/zshrc`
2. Or create new scripts in `bin/`

---

## 🔐 Security Notes

### Permissions

**Files owned by stranger:**
- `/home/stranger/*` (all files)
- `~stranger/.zshrc`
- `~stranger/.config/aichat/*`

**Files owned by root:**
- `/usr/local/bin/deck-daemon`
- `/usr/local/bin/byte`
- `/persistent/deck_state.json` (created by daemon)

**Executable permissions:**
```
-rwxr-xr-x  deck-daemon
-rwxr-xr-x  byte
-rw-r--r--  deck_state.json
-rw-r--r--  .zshrc
```

### Network Access

**Outbound connections:**
- Container → Host (localhost:11433 for LM Studio)
- Container → GitHub (for ZSH plugin installation)

**Inbound connections:**
- None required

**Firewall:**
- No ports need to be opened
- Uses host network mode for simplicity

---

## 🧪 Testing Checklist

After deployment, verify:

- [ ] Container created and running
- [ ] Daemon running (`ps aux | grep deck-daemon`)
- [ ] BYTE responds (`byte "test"`)
- [ ] ZSH plugins loaded (try tab completion)
- [ ] Tier badge shows in prompt
- [ ] Create backup → Achievement unlocks
- [ ] State persists (`cat /persistent/deck_state.json`)
- [ ] Hints display after achievements
- [ ] `objectives` command works
- [ ] `progress` command shows JSON

---

## 📝 Version History

### v1.0.0 (2025-10-31)
- Initial release
- Bronze tier content
- Daemon with inotify support
- BYTE LLM integration
- Manual ZSH plugin installation
- Complete deployment automation

---

## 🚀 Future Enhancements

**Planned:**
- Silver tier content (process management)
- Gold tier content (storage systems)
- Additional achievements
- More interactive tutorials
- Multiplayer state sharing (optional)
- Web dashboard for progress tracking

**Ideas:**
- Randomized file locations (roguelike elements)
- Time-based challenges
- Cooperative mode
- Leaderboards (local)

---

## 📄 License

**DECK Adventure** - Educational project
Based on Red Hat RHCSA curriculum (RH124/RH134)

Components:
- `aichat` - Apache 2.0 License
- ZSH plugins - MIT License (various authors)
- DECK game logic - Custom (educational use)

---

## 🤝 Credits

**Concept & Development:**
- Liam (user) - Vision and design
- Claude (assistant) - Implementation

**Technologies:**
- Alpine Linux - Minimal container OS
- ZSH - Shell
- Python 3 - Daemon and scripting
- aichat - LLM integration
- LM Studio - Local LLM server
- qwen3-vl-8b - Language model

**Inspired by:**
- bashcrawl
- vim-adventures
- Red Hat System Administration courses

---

**Package complete and ready for deployment!**
