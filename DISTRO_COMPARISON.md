# DECK Adventure - Distribution Comparison

**Tested:** Alpine Linux (minimal) vs Ubuntu (full-featured)

---

## Test Results

| Feature | Alpine 3.22 | Ubuntu 24.04 | Notes |
|---------|-------------|--------------|-------|
| **Container Status** | ✅ Running | ✅ Running | Both functional |
| **Daemon** | ✅ inotify mode | ✅ inotify mode | Real-time file watching |
| **ZSH** | ✅ Working | ✅ Working | Custom config loaded |
| **Python** | 3.12.12 | 3.12.3 | Both compatible |
| **inotify-simple** | ✅ Installed | ✅ Installed | Filesystem watching |
| **Init System** | None (container) | None (container) | Expected |
| **Package Manager** | apk | apt | Different workflows |
| **Size** | ~93 MB | ~400+ MB | Alpine much smaller |

---

## Init System Support

### Container Reality

**Both Alpine and Ubuntu containers:**
- PID 1: `sleep infinity` (keeps container alive)
- No systemd/OpenRC running
- Daemon runs as background process

**This is normal** - containers ≠ VMs. They don't run full init systems.

### Bare Metal / VM Support

For running on actual servers/VMs, we've created init files:

#### systemd (Ubuntu, Arch, RHEL, Fedora)

**File:** `setup/deck-daemon.service`

**Installation:**
```bash
sudo cp setup/deck-daemon.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable deck-daemon
sudo systemctl start deck-daemon
```

**Features:**
- Auto-restart on failure
- Logging to journald
- Starts after network
- Security hardening (NoNewPrivileges, PrivateTmp)

#### OpenRC (Alpine, Gentoo)

**File:** `setup/deck-daemon.openrc`

**Installation:**
```bash
sudo cp setup/deck-daemon.openrc /etc/init.d/deck-daemon
sudo chmod +x /etc/init.d/deck-daemon
sudo rc-update add deck-daemon default
sudo rc-service deck-daemon start
```

**Features:**
- Auto-restart on failure
- PID file management
- Dependency tracking (after localmount)

---

## Package Installation Differences

### Alpine (apk)

```bash
apk update
apk add python3 py3-pip zsh git curl wget jq
pip3 install --break-system-packages inotify-simple
```

**Pros:**
- Tiny base image (~5 MB)
- Fast package installation
- Minimal attack surface

**Cons:**
- Uses musl libc (occasional compatibility issues)
- Smaller package repository
- Some Python packages need manual compilation

### Ubuntu (apt)

```bash
apt-get update
apt-get install -y python3 python3-pip zsh git curl wget jq
pip3 install --break-system-packages inotify-simple
```

**Pros:**
- glibc (wider compatibility)
- Huge package repository
- More familiar to most users

**Cons:**
- Larger base image (~80 MB)
- Slower package installation
- More dependencies

---

## Daemon Behavior

### Both Distributions

**Daemon Mode:** Auto-detects Linux → uses inotify (real-time)

```
[DECK Daemon] Auto-detected Linux: using inotify mode
[DECK Daemon] Running in inotify mode (real-time)
[DECK Daemon] Watching: /home/stranger
```

**Performance:**
- Alpine: ~14 MB RAM usage
- Ubuntu: ~14 MB RAM usage
- Both: Instant file event detection

---

## ZSH Configuration

### Both Distributions

**Shell:** ZSH 5.9+
**Config:** Custom .zshrc with DECK integration
**Features:**
- Tier badge in prompt
- Git branch display
- Daemon notification checking
- Manual plugin loading
- DECK aliases (byte, objectives, etc.)

**Completions:** Working on both
**History:** Working on both
**Prompt:** Working on both

---

## Network Access

### Both Distributions

**Container → Host:**
- Can access host services via localhost
- LM Studio accessible on port 11433
- Volume mounting working

**DNS:**
- Both use host DNS
- External network access working

---

## File Permissions

### Differences

**Alpine:**
- Uses BusyBox utilities
- Minimal user database
- stranger: UID/GID varies

**Ubuntu:**
- Uses GNU coreutils
- Full user system
- stranger: UID/GID 1000+

**Impact:** None for DECK Adventure - both work identically

---

## Recommendations

### Use Alpine When:
- ✅ Deploying to production (smaller image)
- ✅ Security is priority (minimal attack surface)
- ✅ Resources are limited
- ✅ You want faster startup times

### Use Ubuntu When:
- ✅ Developing/testing (wider compatibility)
- ✅ Need specific packages not in Alpine
- ✅ Familiarity with Debian-based systems
- ✅ Using compiled binaries (glibc)

### For DECK Adventure:

**Both work perfectly!** Choose based on:
- **Learning:** Ubuntu (more familiar)
- **Production:** Alpine (smaller, faster)
- **Desktop:** Either (no difference in UX)

---

## Container Commands

### Alpine

```bash
# Create
container create --name deck-alpine --volume ~/container_shared:/shared alpine

# Run
container run -d --name deck-alpine --volume ~/container_shared:/shared alpine sleep infinity

# Enter
container exec -it deck-alpine su - stranger
```

### Ubuntu

```bash
# Create
container create --name deck-ubuntu --volume ~/container_shared:/shared ubuntu

# Run
container run -d --name deck-ubuntu --volume ~/container_shared:/shared ubuntu sleep infinity

# Enter
container exec -it deck-ubuntu su - stranger
```

---

## Current Status

### deck-adventure (Alpine)
- ✅ Running: 192.168.65.4
- ✅ Daemon: PID 71 (inotify mode)
- ✅ User: stranger (zsh)
- ✅ State: /persistent/deck_state.json

### deck-ubuntu (Ubuntu)
- ✅ Running: 192.168.65.5
- ✅ Daemon: PID 4942 (inotify mode)
- ✅ User: stranger (zsh)
- ✅ State: /persistent/deck_state.json

**Both fully functional and identical from player perspective!**

---

## Init System Files Location

**In deployment package:**
- `setup/deck-daemon.service` - systemd unit file
- `setup/deck-daemon.openrc` - OpenRC init script

**When installed:**
- systemd: `/etc/systemd/system/deck-daemon.service`
- OpenRC: `/etc/init.d/deck-daemon`

**Container usage:** Neither needed - daemon runs as background process

---

## Testing Checklist

### Alpine
- [x] Container starts
- [x] Packages install
- [x] Daemon runs (inotify mode)
- [x] ZSH config loads
- [x] User can login
- [x] State file created
- [x] Game content deployed

### Ubuntu
- [x] Container starts
- [x] Packages install
- [x] Daemon runs (inotify mode)
- [x] ZSH config loads
- [x] User can login
- [x] State file created
- [x] Game content deployed

---

## Conclusion

**DECK Adventure is distribution-agnostic!**

✅ Works on minimal systems (Alpine)
✅ Works on full systems (Ubuntu)
✅ Init files provided for bare metal
✅ Container approach works universally

Choose your preferred distribution based on your use case - the game experience is identical.
