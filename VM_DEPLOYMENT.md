# DECK Adventure - VM Deployment Guide

Complete guide for deploying DECK Adventure on virtual machines with full init system support.

---

## Overview

DECK Adventure can run on:
- **Alpine Linux** (OpenRC init system) - Minimal, fast
- **Ubuntu/Debian** (systemd) - Most common
- **RHEL/Fedora/Rocky** (systemd) - Enterprise
- **Arch Linux** (systemd) - Rolling release

The installer automatically detects your OS and init system, then configures everything appropriately.

---

## Prerequisites

### System Requirements

**Minimum:**
- CPU: 1 core
- RAM: 512 MB
- Disk: 2 GB
- Network: Internet access for installation

**Recommended:**
- CPU: 2+ cores
- RAM: 2 GB
- Disk: 10 GB
- Network: Local LM Studio server on port 11433

### Required Permissions
- Root/sudo access
- Internet connectivity during installation

---

## Quick Start

### 1. Download DECK Adventure

```bash
# Clone or download the deployment package
git clone https://github.com/yourusername/deck-adventure.git
cd deck-adventure

# Or if you have a tarball:
tar xzf deck-adventure.tar.gz
cd deck-adventure
```

### 2. Run Installer

```bash
sudo bash install.sh
```

The installer will:
1. Detect your OS and init system
2. Install all dependencies
3. Create the `stranger` user
4. Deploy all DECK files
5. Configure the daemon as a system service
6. Start the daemon automatically

### 3. Start Playing

```bash
# Switch to stranger user
su - stranger

# Check your tier
tier

# Get your first objective
objectives

# Ask BYTE for help
byte "How do I get started?"
```

---

## Installation Details

### What Gets Installed

**System Packages:**
- Python 3 + pip
- ZSH shell
- git, curl, wget, jq
- ncurses, ca-certificates

**Python Packages:**
- inotify-simple (for filesystem watching)

**Binaries:**
- `/usr/local/bin/deck-daemon` - Main game daemon
- `/usr/local/bin/byte` - LLM assistant wrapper
- `/usr/local/bin/aichat` - LLM client

**User:**
- Username: `stranger`
- Home: `/home/stranger`
- Shell: `/bin/zsh`
- Config: Custom `.zshrc` with DECK integration

**Directories:**
- `/persistent/` - Game state storage
- `/var/log/deck/` - Daemon logs
- `/home/stranger/.config/aichat/` - BYTE configuration

**Services:**
- `deck-daemon` (systemd or OpenRC)
- Auto-starts on boot
- Auto-restarts on failure

---

## VM Recommendations

### VirtualBox

**Settings:**
- Type: Linux
- Version: Ubuntu 64-bit (or Alpine Linux)
- Base Memory: 2048 MB
- Disk: 10 GB (dynamically allocated)
- Network: Bridged Adapter (for LM Studio access)

**Installation:**
```bash
# Install Ubuntu Server 24.04 or Alpine Linux 3.20
# During install, create a user (not stranger)
# After OS install, run:
sudo bash install.sh
```

### VMware

**Settings:**
- Guest OS: Linux (Ubuntu 64-bit or Other Linux 6.x for Alpine)
- Memory: 2 GB
- Disk: 10 GB
- Network: NAT or Bridged

### UTM (Mac)

**Settings:**
- System: ARM64 (Apple Silicon) or x86_64 (Intel)
- Memory: 2048 MB
- Disk: 10 GB
- Network: Shared Network

### Parallels (Mac)

**Settings:**
- Type: Linux
- Distribution: Ubuntu or Other Linux
- Memory: 2 GB
- Network: Shared Network

---

## Supported Distributions

### Alpine Linux (Recommended for Learning)

**Why Alpine:**
- Minimal system (great for understanding Linux basics)
- OpenRC init system (simpler than systemd)
- Fast and lightweight
- Uses musl libc (not glibc)

**Installation:**
```bash
# Download Alpine Standard ISO
# Boot and run:
setup-alpine

# After basic setup:
apk add bash sudo
adduser yourname
adduser yourname wheel

# As yourname:
sudo bash install.sh
```

### Ubuntu Server (Recommended for Familiarity)

**Why Ubuntu:**
- Most popular Linux distribution
- systemd (industry standard)
- Huge package repository
- Great documentation

**Installation:**
```bash
# Download Ubuntu Server 24.04 ISO
# Install with default options
# After install:
sudo bash install.sh
```

### RHEL/Rocky Linux (Recommended for RHCSA Exam Prep)

**Why RHEL:**
- Actual exam environment
- systemd + SELinux
- Enterprise tools (subscription-manager, yum/dnf)
- Closest to real-world RHCSA

**Installation:**
```bash
# Download Rocky Linux 9 ISO (RHEL clone, free)
# Install with Server with GUI or Minimal
# After install:
sudo bash install.sh
```

### Arch Linux (For Advanced Users)

**Why Arch:**
- Rolling release (always up-to-date)
- Minimal by default
- Teaches system building from scratch
- Excellent wiki

**Installation:**
```bash
# After base Arch install:
pacman -S sudo
# Create user and add to wheel group
sudo bash install.sh
```

---

## Network Configuration

### LM Studio Connection

DECK Adventure needs to connect to LM Studio for BYTE to work.

**Option 1: LM Studio on Host Machine**

If running LM Studio on your host (Mac/Windows/Linux):

1. Configure VM networking as **Bridged** or **NAT**
2. Find your host IP:
   - Mac: `ifconfig | grep "inet "`
   - Windows: `ipconfig`
   - Linux: `ip addr`

3. Update aichat config in VM:
```bash
su - stranger
nano ~/.config/aichat/config.yaml
```

Change `api_base` to your host IP:
```yaml
api_base: http://192.168.1.100:11433/v1  # Your host IP
```

**Option 2: LM Studio in Same VM**

You can install LM Studio directly in the VM (if GUI available):

```yaml
api_base: http://localhost:11433/v1
```

**Option 3: Remote LM Studio Server**

Point to any accessible LM Studio instance:

```yaml
api_base: http://remote-server.local:11433/v1
```

### Testing Connectivity

```bash
# From VM, test connection to LM Studio
curl http://YOUR_HOST_IP:11433/v1/models

# Should return JSON with available models
```

---

## Service Management

### systemd (Ubuntu, RHEL, Arch)

**View status:**
```bash
sudo systemctl status deck-daemon
```

**View logs:**
```bash
# Journald
sudo journalctl -u deck-daemon -f

# File logs
sudo tail -f /var/log/deck/daemon.log
```

**Restart:**
```bash
sudo systemctl restart deck-daemon
```

**Stop/Start:**
```bash
sudo systemctl stop deck-daemon
sudo systemctl start deck-daemon
```

**Disable auto-start:**
```bash
sudo systemctl disable deck-daemon
```

### OpenRC (Alpine)

**View status:**
```bash
sudo rc-service deck-daemon status
```

**View logs:**
```bash
sudo tail -f /var/log/deck/daemon.log
```

**Restart:**
```bash
sudo rc-service deck-daemon restart
```

**Stop/Start:**
```bash
sudo rc-service deck-daemon stop
sudo rc-service deck-daemon start
```

**Disable auto-start:**
```bash
sudo rc-update del deck-daemon default
```

---

## Troubleshooting

### Daemon Not Running

**Check status:**
```bash
# systemd
sudo systemctl status deck-daemon

# OpenRC
sudo rc-service deck-daemon status

# Manual check
ps aux | grep deck-daemon
```

**Check logs:**
```bash
tail -50 /var/log/deck/daemon.log
```

**Start manually (for debugging):**
```bash
sudo /usr/local/bin/deck-daemon --watch /home/stranger --interval 2
```

### BYTE Not Responding

**Check aichat installation:**
```bash
which aichat
aichat --version
```

**Test aichat directly:**
```bash
aichat --model lmstudio:qwen/qwen3-vl-8b "test"
```

**Check config:**
```bash
cat ~/.config/aichat/config.yaml
```

**Verify LM Studio connection:**
```bash
curl http://YOUR_LM_STUDIO_IP:11433/v1/models
```

### State File Issues

**Check state file:**
```bash
ls -la /persistent/deck_state.json
jq . /persistent/deck_state.json
```

**Reset state:**
```bash
sudo rm /persistent/deck_state.json
sudo systemctl restart deck-daemon
# New state will be created
```

### Permission Issues

**Fix stranger home permissions:**
```bash
sudo chown -R stranger:stranger /home/stranger
sudo chmod 755 /home/stranger
```

**Fix persistent directory:**
```bash
sudo chmod 755 /persistent
sudo chown root:root /persistent
```

---

## Uninstallation

```bash
cd deck-adventure
sudo bash uninstall.sh
```

This will:
1. Stop the daemon service
2. Remove all binaries
3. Delete the `stranger` user
4. Remove `/persistent/` and `/var/log/deck/`
5. Optionally remove dependencies

---

## Advanced Configuration

### Custom Watch Directory

Edit service file:

**systemd:**
```bash
sudo nano /etc/systemd/system/deck-daemon.service
# Change: --watch /home/stranger
sudo systemctl daemon-reload
sudo systemctl restart deck-daemon
```

**OpenRC:**
```bash
sudo nano /etc/init.d/deck-daemon
# Change: command_args="--watch /home/stranger --interval 2"
sudo rc-service deck-daemon restart
```

### Multiple Users

Create additional game users:

```bash
# Create new user
sudo useradd -m -s /bin/zsh apprentice

# Copy config
sudo cp -r /home/stranger/.zshrc /home/apprentice/
sudo cp -r /home/stranger/.config /home/apprentice/
sudo chown -R apprentice:apprentice /home/apprentice

# Each user gets their own state
# Daemon watches all home directories
```

### Custom LM Studio Model

Edit BYTE config:

```bash
nano ~/.config/aichat/config.yaml
```

Change model:
```yaml
model: lmstudio:your-custom-model
```

---

## Production Deployment

### Security Considerations

**Firewall:**
```bash
# systemd
sudo ufw allow 22/tcp  # SSH only

# OpenRC
sudo apk add iptables
# Configure iptables
```

**SELinux (RHEL):**
```bash
# If SELinux is enforcing, you may need:
sudo semanage fcontext -a -t user_home_t "/home/stranger(/.*)?"
sudo restorecon -R /home/stranger
```

**Updates:**
```bash
# Keep system updated
# Alpine:
sudo apk upgrade

# Ubuntu:
sudo apt update && sudo apt upgrade

# RHEL:
sudo dnf update
```

### Backup Strategy

**State file:**
```bash
# Backup game state
sudo cp /persistent/deck_state.json /backup/deck_state_$(date +%Y%m%d).json
```

**User data:**
```bash
# Backup stranger home
sudo tar czf /backup/stranger_home_$(date +%Y%m%d).tar.gz /home/stranger
```

**Automated backups:**
```bash
# Add to cron
sudo crontab -e

# Daily backup at 2 AM
0 2 * * * cp /persistent/deck_state.json /backup/deck_state_$(date +\%Y\%m\%d).json
```

---

## Performance Tuning

### Daemon Interval

Lower interval = more responsive, higher CPU usage:

```bash
# Default: 2 seconds
# Fast: 1 second
# Slow: 5 seconds

# Edit service file and change:
--interval 1
```

### Inotify Limits

If watching many files:

```bash
# Increase inotify limits
echo "fs.inotify.max_user_watches=524288" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

---

## Next Steps

1. **Complete Bronze Tier** - Learn basic file operations
2. **Unlock Silver Tier** - Master process management
3. **Progress to Gold** - Storage and networking
4. **Build Custom Curriculum** - Add your own challenges
5. **Deploy to Students** - Share VMs or install scripts

---

## Support & Resources

**Logs Location:**
- systemd: `journalctl -u deck-daemon` + `/var/log/deck/daemon.log`
- OpenRC: `/var/log/deck/daemon.log`

**State File:**
- `/persistent/deck_state.json`

**User Config:**
- `/home/stranger/.zshrc`
- `/home/stranger/.config/aichat/`

**Documentation:**
- `README.md` - Overview
- `SETUP_COMPLETE.md` - Container setup (reference)
- `DISTRO_COMPARISON.md` - Distribution differences

---

**Happy Learning! 🎓**
