# DECK Adventure - Progressive Curriculum
## From Scattered Chaos to True Ownership

---

# Core Philosophy

**The Current Lie:**
> "Portable environments" don't exist. Your package manager scatters software across `/usr/bin`, `/lib`, `/etc`, `/var`. You don't own it. You can't move it. You can only reinstall it and hope.

**The DECK Truth:**
> Your environment lives in `/__slash/`. You own every byte. Legacy FHS is just a compatibility shim maintained by middleware. Transfer is `tar`. Reproduction is YAML + scripts. True portability.

---

# Progression Arc

```
BRONZE: Witness the Problem
  ↓
  Understand you don't own your environment
  Build /__slash structure
  Create your owned space

SILVER: Build Ownership
  ↓
  Symlink FHS → /__slash (compatibility + ownership)
  Transfer /__slash between systems
  Prove portability works

GOLD: Achieve Determinism
  ↓
  Declarative configuration (resolve/)
  A/B profile switching
  Reproducible environments

PLATINUM: Master Sovereignty
  ↓
  Create your own profile
  Share with others
  True digital independence
```

---

# BRONZE TIER: The Awakening
**Theme:** You don't own your environment. Let's fix that.

## Quest 1: The Scattered Truth
**Objective:** See how package managers scatter your software

**BYTE Intro:**
```
Welcome to DECK Adventure.

First lesson: You don't own your software.

Pick a program you use. Let's say... git.

Run this: dpkg -L git 2>/dev/null || rpm -ql git

Tell me what you see.

- BYTE
```

**Tasks:**
```bash
# On Ubuntu/Debian:
dpkg -L git | head -20

# On RHEL/Alpine:
apk info -L git | head -20

# Output shows files scattered across:
# /usr/bin/git
# /usr/lib/git-core/...
# /usr/share/git/...
# /etc/gitconfig
```

**BYTE Response:**
```
See that?

One program. Dozens of files.
Scattered across four directories.

You installed git.
But do you OWN it?

Can you tar up JUST git and move it?
Can you extract YOUR git installation?

No.

The package manager owns it.
The system owns it.
You just... use it.

We're changing that.

- BYTE
```

**Achievement:** "Witness the Scatter" - Discovered how package managers fragment software

**Skills Taught:**
- `dpkg -L` / `rpm -ql` / `apk info -L`
- Understanding file installation patterns
- Critical thinking about ownership

---

## Quest 2: The Ownership Problem
**Objective:** Try to "backup" your environment the traditional way

**BYTE Briefing:**
```
Let's say you want to move your environment
to a new machine.

Traditional approach:

1. List installed packages
2. Copy dotfiles
3. Write install script
4. Hope it works on new system

Try it. See how far you get.

dpkg --get-selections > packages.txt
ls ~/.config

Now imagine restoring that on a different distro.

Good luck.

- BYTE
```

**Tasks:**
```bash
# Generate package list
dpkg --get-selections > /tmp/packages.txt
# or: rpm -qa > /tmp/packages.txt
# or: apk info > /tmp/packages.txt

# List your configs
ls -la ~ | grep "^\."

# Count how many config files you have
find ~ -name ".*" -type f | wc -l
```

**BYTE Response:**
```
Package list: ✓
Dotfiles: ✓

But you don't have:
- The actual binaries
- System-wide configs in /etc
- Libraries in /usr/lib
- Service definitions
- Cron jobs
- System state

And your package list?
Only works on the SAME distro.

Ubuntu packages don't install on RHEL.
RHEL packages don't work on Alpine.

"Portable environment" is a lie.

Unless...

- BYTE
```

**Achievement:** "The Backup Illusion" - Attempted traditional environment backup

**Skills Taught:**
- Package listing commands
- Dotfile discovery
- Understanding environment scope

---

## Quest 3: Build Your Territory
**Objective:** Create the `/__slash/` structure

**BYTE Briefing:**
```
New approach: Own the locality.

We're building /__slash/

Three layers:

physical/  - Hardware (dev, volumes, core)
software/  - Software (apps, libraries, services)
  └── pillar/ - Middleware (the bridge)
deck/      - Users (your actual home)

Create it:

sudo mkdir -p /__slash/{physical,software,deck}

Then check: ls -la / | grep __slash

- BYTE
```

**Tasks:**
```bash
# Create root structure
sudo mkdir -p /__slash/physical
sudo mkdir -p /__slash/software
sudo mkdir -p /__slash/deck

# Verify
ls -la / | grep __slash

# Take ownership of your space
sudo mkdir -p /__slash/deck/$USER
sudo chown -R $USER:$USER /__slash/deck/$USER
```

**BYTE Response:**
```
There it is.

/__slash/

YOUR territory at root level.
Not hidden in /home.
Not scattered across /usr.

Right there. Top level. Yours.

Most users never touch /.
You just claimed it.

- BYTE
```

**Achievement:** "Digital Homesteader" - Created /__slash structure

**Skills Taught:**
- Creating directories in /
- Root vs user permissions
- `chown` for ownership
- Strategic filesystem placement

---

## Quest 4: Physical Layer
**Objective:** Build hardware abstraction layer

**BYTE Briefing:**
```
/__slash/physical/

Hardware layer. Things that touch metal.

Create:

mkdir -p /__slash/physical/dev
mkdir -p /__slash/physical/volumes
mkdir -p /__slash/physical/core

Dev: Device mappings (eventually bind mount /dev)
Volumes: Mount points (your drives, USB, etc)
Core: Hardware-specific (CPU, RAM, PCI)

- BYTE
```

**Tasks:**
```bash
cd /__slash/physical
mkdir -p dev volumes core

# Later we'll do:
# sudo mount --bind /dev /__slash/physical/dev
# But not yet. Just structure for now.

ls -la /__slash/physical
```

**BYTE Response:**
```
Physical layer ready.

Right now it's empty.
Eventually, /__slash/physical/dev will mirror /dev
through a bind mount.

Devices visible through YOUR hierarchy.
Not the system's.

- BYTE
```

**Achievement:** "Hardware Aware" - Created physical layer

---

## Quest 5: Software Layer
**Objective:** Build software organization structure

**BYTE Briefing:**
```
/__slash/software/

Where your programs ACTUALLY live.

Create:

mkdir -p /__slash/software/apps
mkdir -p /__slash/software/libraries
mkdir -p /__slash/software/services

Apps: Binaries (git, vim, tmux...)
Libraries: Shared libs (.so files)
Services: Daemons, systemd units

This REPLACES:
/bin, /usr/bin, /opt → apps/
/lib, /lib64, /usr/lib → libraries/
/etc, /etc/systemd → services/

Clean. Organized. YOURS.

- BYTE
```

**Tasks:**
```bash
cd /__slash/software
mkdir -p apps libraries services

# Set ownership
sudo chown -R $USER:$USER /__slash/software

ls -la /__slash/software
```

**BYTE Response:**
```
Software layer built.

Compare:

FHS way:
  /bin, /sbin, /usr/bin, /usr/local/bin, /opt

DECK way:
  /__slash/software/apps

One directory. Clear purpose.
No guessing where things are.

- BYTE
```

**Achievement:** "Software Architect" - Organized software layer

---

## Quest 6: Pillar - The Middleware
**Objective:** Create the translation engine

**BYTE Briefing:**
```
/__slash/software/pillar/

The magic layer.

Four subdirectories:

resolve/  - What SHOULD be (your declarations)
manage/   - Scripts that make it so
observe/  - Logs, state, monitoring
stash/    - Temp files, cache

Pillar is the BRIDGE.
You declare in resolve/.
Middleware in manage/ makes it happen.
Results logged in observe/.

This is how you own your environment
while keeping FHS compatibility.

- BYTE
```

**Tasks:**
```bash
cd /__slash/software/pillar

mkdir -p resolve/{packages,services,mounts}
mkdir -p manage/{scripts,hooks,services}
mkdir -p observe/{logs,state,reports}
mkdir -p stash/{tmp,cache,lock}

tree -L 2 /__slash/software/pillar || find /__slash/software/pillar -type d
```

**BYTE Response:**
```
Pillar complete.

This is the difference between
"using a system" and "owning a system."

You don't run: apt install git
You write: /__slash/software/pillar/resolve/packages/base.yaml

Middleware reads it. Installs it. Logs it.

Declarative. Reproducible. Auditable.

- BYTE
```

**Achievement:** "Middleware Mindset" - Built pillar infrastructure

**Skills Taught:**
- Declarative vs imperative thinking
- Middleware concepts
- Separation of concerns (resolve/manage/observe)

---

## Quest 7: Your True Home
**Objective:** Create user space in /__slash/deck/

**BYTE Briefing:**
```
/__slash/deck/$USER/

Your ACTUAL home. Not /home/$USER.

Create your structure:

mkdir -p /__slash/deck/$USER/projects
mkdir -p /__slash/deck/$USER/vault
mkdir -p /__slash/deck/$USER/configs
mkdir -p /__slash/deck/$USER/media
mkdir -p /__slash/deck/$USER/scratch

Projects: Work files
Vault: Encrypted secrets
Configs: Your dotfiles (the real ones)
Media: Photos, videos, music
Scratch: Temporary workspace

- BYTE
```

**Tasks:**
```bash
cd /__slash/deck/$USER

mkdir projects vault configs media scratch

# Create a test project
mkdir projects/hello-deck
cat > projects/hello-deck/README.md << 'EOF'
# Hello DECK

Location: /__slash/deck/$USER/projects/hello-deck

This is MY space. Not /home/$USER/projects.
I own the bytes. I own the locality.
EOF

ls -la
```

**BYTE Response:**
```
Welcome home.

Not /home/$USER (symlink to /var/home on some distros)
Not ~ (shell expansion of wherever /home points)

/__slash/deck/$USER

Explicit. Owned. Real.

This is where you live now.

- BYTE
```

**Achievement:** "True Home" - Created owned userspace

**Skills Taught:**
- User directory organization
- Explicit vs implicit paths
- File ownership concepts

---

## Quest 8: First Ownership Test
**Objective:** Move a config file into /__slash and symlink it

**BYTE Briefing:**
```
Time to prove ownership.

Pick a config. Let's say .vimrc

Traditional: lives at ~/.vimrc
DECK: lives at /__slash/deck/$USER/configs/vim/vimrc

Steps:
1. Move .vimrc into /__slash
2. Symlink back so vim still finds it
3. Now you OWN the config

Do it.

- BYTE
```

**Tasks:**
```bash
# Create vim config in DECK space
mkdir -p /__slash/deck/$USER/configs/vim

# If you have a .vimrc, move it. Otherwise create one.
if [ -f ~/.vimrc ]; then
    mv ~/.vimrc /__slash/deck/$USER/configs/vim/vimrc
else
    cat > /__slash/deck/$USER/configs/vim/vimrc << 'EOF'
" DECK-managed vim config
set number
set expandtab
set tabstop=4
syntax on
EOF
fi

# Symlink back
ln -sf /__slash/deck/$USER/configs/vim/vimrc ~/.vimrc

# Test
ls -la ~/.vimrc
cat ~/.vimrc | head -5
```

**BYTE Response:**
```
See that symlink?

~/.vimrc → /__slash/deck/$USER/configs/vim/vimrc

Vim still finds it at ~/.vimrc (compatibility)
But the REAL file is in /__slash (ownership)

Now tar up /__slash/deck/$USER/configs
Move to new machine
Recreate symlink
Identical vim config

THAT'S ownership.

- BYTE
```

**Achievement:** "Config Sovereignty" - Moved first config to /__slash

**Skills Taught:**
- `ln -sf` for symbolic links
- Config file relocation
- Symlink-based compatibility

---

# BRONZE TIER COMPLETION

**BYTE Summary:**
```
Bronze complete.

You built:
- /__slash/physical (hardware layer)
- /__slash/software (program layer)
- /__slash/software/pillar (middleware layer)
- /__slash/deck/$USER (your true home)

You understand:
- Package managers scatter your software (you don't own it)
- Traditional backups are incomplete
- /__slash gives you locality ownership
- Symlinks provide compatibility

Next tier: We make FHS point to /__slash.
Then we prove portability.

- BYTE
```

**Stats:**
- Directories created: 20+
- Configs moved: 1+
- Symlinks created: 1+
- Understanding: Why ownership matters

---

# SILVER TIER: Building Compatibility
**Theme:** Make FHS a facade. Own the reality.

## Quest 9: The Compatibility Shim
**Objective:** Understand why we keep FHS directories

**BYTE Briefing:**
```
Question: If /__slash is better, why not delete /usr?

Answer: Compatibility.

Every binary ever compiled expects:
- Libraries in /lib or /usr/lib
- Configs in /etc
- Binaries in /bin or /usr/bin

We can't rewrite all software.

Solution: Keep FHS as a FACADE.

/usr/bin → symlink to /__slash/software/apps/bin
/etc → symlink to /__slash/software/services/configs
/lib → symlink to /__slash/software/libraries

Binaries see FHS paths.
Reality lives in /__slash.

- BYTE
```

**No tasks yet, just concept**

**Achievement:** "Compatibility Enlightenment" - Understood the shim strategy

---

## Quest 10: Install to /__slash
**Objective:** Install a package DIRECTLY into /__slash (not via package manager)

**BYTE Briefing:**
```
Let's prove ownership.

We're going to install something to /__slash manually.
Not via apt. Not via dnf.
Direct ownership.

Pick something simple. htop (process monitor).

Download source. Compile. Install to /__slash.

- BYTE
```

**Tasks:**
```bash
# Create build directory
mkdir -p /__slash/software/pillar/stash/build
cd /__slash/software/pillar/stash/build

# Download htop source
wget https://github.com/htop-dev/htop/releases/download/3.3.0/htop-3.3.0.tar.xz
tar -xf htop-3.3.0.tar.xz
cd htop-3.3.0

# Install dependencies (via system package manager for now)
sudo apt-get install -y libncurses-dev || \
sudo dnf install -y ncurses-devel || \
sudo apk add ncurses-dev

# Configure to install to /__slash
./configure --prefix=/__slash/software/apps/htop

# Build and install
make
make install

# Verify
ls /__slash/software/apps/htop/bin/
/__slash/software/apps/htop/bin/htop --version
```

**BYTE Response:**
```
You just installed software DIRECTLY to /__slash.

No package manager.
No scattered files.
No system database.

htop lives entirely in:
/__slash/software/apps/htop/

Want to move it? Copy that directory.
Want to backup? Tar that directory.
Want to remove? Delete that directory.

YOU own it.

- BYTE
```

**Achievement:** "Direct Installation" - Installed software to /__slash

**Skills Taught:**
- `./configure --prefix`
- Source compilation
- Make and make install
- Directory-based software ownership

---

## Quest 11: Create FHS Compatibility Symlinks
**Objective:** Make FHS point into /__slash

**BYTE Briefing:**
```
Now we create the shim.

We'll make /usr/local/bin point into /__slash
So system can find your htop.

Create:
/usr/local/bin/htop → /__slash/software/apps/htop/bin/htop

Now run: htop

System sees it in FHS path.
Reality lives in /__slash.

- BYTE
```

**Tasks:**
```bash
# Create symlink in FHS
sudo ln -sf /__slash/software/apps/htop/bin/htop /usr/local/bin/htop

# Verify
which htop
# Should show: /usr/local/bin/htop

ls -la /usr/local/bin/htop
# Should show: → /__slash/software/apps/htop/bin/htop

# Run it
htop --version
```

**BYTE Response:**
```
Perfect.

System finds htop in /usr/local/bin (FHS)
Reality lives in /__slash/software/apps/htop (DECK)

That's the shim.

FHS is a facade.
/__slash is the truth.

Scale this to ALL software.
Now you understand DECK.

- BYTE
```

**Achievement:** "Shim Master" - Created FHS compatibility symlinks

**Skills Taught:**
- Symlink-based abstraction
- PATH manipulation
- Compatibility layers

---

## Quest 12: First Transfer Test
**Objective:** Tar up /__slash, move to another container, restore

**BYTE Briefing:**
```
Proof time.

Can you ACTUALLY transfer your environment?

Let's test:

1. Tar up /__slash
2. Move to a fresh container
3. Extract
4. Recreate symlinks
5. Verify htop works

This is the portability test.

- BYTE
```

**Tasks:**
```bash
# On current system:
cd /
sudo tar -czf /tmp/slash-backup.tar.gz __slash

# Verify archive
ls -lh /tmp/slash-backup.tar.gz

# Size should be reasonable (a few MB for what we've built)

# --- SWITCH TO NEW CONTAINER/VM ---

# On new system (fresh Ubuntu/Alpine/RHEL):
cd /
sudo tar -xzf /tmp/slash-backup.tar.gz

# Recreate symlink
sudo ln -sf /__slash/software/apps/htop/bin/htop /usr/local/bin/htop

# Test
htop --version

# SUCCESS = Same htop on different system, no reinstall!
```

**BYTE Response:**
```
Did it work?

If yes: You just transferred SOFTWARE between systems.
Not a package list. Not an install script.
The ACTUAL BINARY.

That's ownership.
That's portability.

Traditional way: Reinstall from repo (different binary, network required)
DECK way: Copy your binary (identical, offline capable)

You proved it.

- BYTE
```

**Achievement:** "Portability Proven" - Transferred /__slash between systems

**Skills Taught:**
- Tarball creation and extraction
- Environment transfer
- Cross-system compatibility testing

---

## Quest 13: Declarative Package Manifest
**Objective:** Create resolve/ declarations for reproducibility

**BYTE Briefing:**
```
Transfer works. But it's not the ONLY way.

Alternative: Declarative reproduction.

Instead of copying binaries,
declare INTENT.

Create: /__slash/software/pillar/resolve/packages/base.yaml

List what SHOULD be installed.
Middleware reads it and installs via system package manager.

Same result, different method.

- BYTE
```

**Tasks:**
```bash
cat > /__slash/software/pillar/resolve/packages/base.yaml << 'EOF'
# DECK Package Manifest
# Declarative intent - what SHOULD be installed

metadata:
  name: base-system
  description: Core packages for DECK environment
  created: $(date +%Y-%m-%d)

packages:
  # Shell & Terminal
  - zsh
  - tmux
  - tree

  # Editors
  - vim
  - nano

  # Development
  - git
  - make
  - gcc

  # System Tools
  - htop
  - curl
  - wget

  # Security
  - gnupg
  - openssh

notes: |
  This manifest is PORTABLE across distros.
  Middleware translates to:
    - apt install <packages>    (Ubuntu/Debian)
    - dnf install <packages>    (RHEL/Fedora)
    - apk add <packages>        (Alpine)
EOF

cat /__slash/software/pillar/resolve/packages/base.yaml
```

**BYTE Response:**
```
There's your declaration.

This file is 1KB.
Your tarball was 50MB.

Both achieve the same goal:
Reproducible environment on new system.

Tarball = Direct transfer (fast, offline, exact)
Manifest = Declared intent (small, reproducible, flexible)

Use both.

- BYTE
```

**Achievement:** "Declarative Mind" - Created package manifest

**Skills Taught:**
- YAML syntax
- Declarative configuration
- Intent-based system management

---

## Quest 14: Package Sync Middleware
**Objective:** Write script that reads manifest and installs

**BYTE Briefing:**
```
Manifestexists.
Now: Make middleware that READS it.

Create: /__slash/software/pillar/manage/package-sync

Script should:
1. Read resolve/packages/*.yaml
2. Detect system package manager
3. Install missing packages
4. Log results to observe/logs/

- BYTE
```

**Tasks:**
```bash
cat > /__slash/software/pillar/manage/package-sync << 'EOF'
#!/bin/bash
# DECK Middleware: Package Synchronization
# Reads declarative manifests and installs via system package manager

MANIFEST="/__slash/software/pillar/resolve/packages/base.yaml"
LOG_FILE="/__slash/software/pillar/observe/logs/package-sync.log"

mkdir -p "$(dirname "$LOG_FILE")"

echo "[$(date)] === Package Sync Started ===" | tee -a "$LOG_FILE"

# Detect package manager
if command -v apt-get >/dev/null 2>&1; then
    PKG_MGR="apt-get install -y"
    PKG_CHECK="dpkg -l"
elif command -v dnf >/dev/null 2>&1; then
    PKG_MGR="dnf install -y"
    PKG_CHECK="rpm -q"
elif command -v apk >/dev/null 2>&1; then
    PKG_MGR="apk add"
    PKG_CHECK="apk info -e"
else
    echo "ERROR: No supported package manager found" | tee -a "$LOG_FILE"
    exit 1
fi

echo "Detected package manager: $PKG_MGR" | tee -a "$LOG_FILE"

# Parse YAML (simple grep-based parsing)
PACKAGES=$(grep "^  - " "$MANIFEST" | sed 's/^  - //')

for pkg in $PACKAGES; do
    if $PKG_CHECK "$pkg" >/dev/null 2>&1; then
        echo "✓ $pkg (already installed)" | tee -a "$LOG_FILE"
    else
        echo "⬇ Installing: $pkg" | tee -a "$LOG_FILE"
        sudo $PKG_MGR "$pkg" >> "$LOG_FILE" 2>&1
        echo "✓ $pkg (installed)" | tee -a "$LOG_FILE"
    fi
done

echo "[$(date)] === Package Sync Complete ===" | tee -a "$LOG_FILE"
EOF

chmod +x /__slash/software/pillar/manage/package-sync

# Run it
/__slash/software/pillar/manage/package-sync
```

**BYTE Response:**
```
Middleware operational.

You just:
1. Declared intent (YAML)
2. Wrote middleware (script)
3. Executed (automated installation)

This is the DECK pattern:

resolve/  - What should be
manage/   - Make it so
observe/  - Log what happened

Declarative. Automated. Auditable.

- BYTE
```

**Achievement:** "Middleware Engineer" - Built package sync middleware

**Skills Taught:**
- Bash scripting
- Package manager detection
- YAML parsing (basic)
- Logging strategies
- Idempotent operations

---

# SILVER TIER COMPLETION

**BYTE Summary:**
```
Silver complete.

You proved:
- Direct transfer (tar /__slash, extract, works)
- Declarative reproduction (YAML + middleware)
- FHS compatibility (symlinks make it transparent)

You own:
- The binaries (in /__slash/software/apps)
- The configs (in /__slash/deck/$USER/configs)
- The process (resolve → manage → observe)

Next tier: Advanced portability.
A/B profiles. Cross-distro. True sovereignty.

- BYTE
```

**Stats:**
- Packages installed to /__slash: 1+ (htop)
- Transfers completed: 1+
- Middleware scripts: 1+
- Environment portability: PROVEN

---

# GOLD TIER: Deterministic Sovereignty
**Theme:** A/B profiles, cross-distro, true independence

## Quest 15: A/B Profile System
**Objective:** Create switchable environment profiles

**BYTE Briefing:**
```
You have ONE environment.
What if you need MULTIPLE?

Use cases:
- Home: Full desktop, media, games
- Work: Dev tools, no distractions
- Travel: Minimal, security-focused
- Recovery: Forensics, no persistence

Solution: A/B profiles.

/__slash/software/pillar/resolve/
├── profiles/
│   ├── home.yaml
│   ├── work.yaml
│   ├── travel.yaml
│   └── recovery.yaml
└── active -> profiles/home.yaml

Switch profile = load different packages/configs.

- BYTE
```

**Tasks:**
```bash
# Create profiles directory
mkdir -p /__slash/software/pillar/resolve/profiles

# Create home profile (full featured)
cat > /__slash/software/pillar/resolve/profiles/home.yaml << 'EOF'
name: home
description: Full desktop environment

packages:
  - zsh
  - vim
  - git
  - tmux
  - htop
  - firefox
  - vlc
  - gimp

configs:
  shell: zsh
  editor: vim

network:
  vpn: false
  firewall: standard
EOF

# Create travel profile (minimal, secure)
cat > /__slash/software/pillar/resolve/profiles/travel.yaml << 'EOF'
name: travel
description: Minimal secure environment for untrusted networks

packages:
  - zsh
  - vim
  - git
  - tmux
  - htop
  - wireguard
  - tor

configs:
  shell: zsh
  editor: vim

network:
  vpn: required
  firewall: strict

restrictions:
  - no_media_apps
  - no_persistent_logs
  - encrypted_only
EOF

# Create work profile
cat > /__slash/software/pillar/resolve/profiles/work.yaml << 'EOF'
name: work
description: Development environment

packages:
  - zsh
  - vim
  - git
  - tmux
  - htop
  - docker
  - kubectl
  - node
  - python3

configs:
  shell: zsh
  editor: vim

network:
  vpn: false
  firewall: standard
EOF

# Set active profile
ln -sf profiles/home.yaml /__slash/software/pillar/resolve/active.yaml

ls -la /__slash/software/pillar/resolve/
```

**BYTE Response:**
```
Three profiles. Three environments.

home: Everything you want
work: Just dev tools
travel: Paranoid minimal

To switch:
  ln -sf profiles/work.yaml active.yaml
  /__slash/software/pillar/manage/package-sync

System reconfigures to match profile.

This is environment determinism.
Load profile = predictable state.

- BYTE
```

**Achievement:** "Profile Architect" - Created A/B profile system

**Skills Taught:**
- Multi-environment management
- Profile-based configuration
- Symbolic link switching
- Context-aware systems

---

## Quest 16: Profile Switcher
**Objective:** Build middleware to switch profiles

**BYTE Briefing:**
```
Profiles exist.
Now: Make switching easy.

Create: /__slash/software/pillar/manage/profile-switch

Usage:
  profile-switch work
  profile-switch travel
  profile-switch home

Script should:
1. Update active.yaml symlink
2. Run package-sync
3. Log the switch

- BYTE
```

**Tasks:**
```bash
cat > /__slash/software/pillar/manage/profile-switch << 'EOF'
#!/bin/bash
# DECK Middleware: Profile Switcher

PROFILE_DIR="/__slash/software/pillar/resolve/profiles"
ACTIVE_LINK="/__slash/software/pillar/resolve/active.yaml"
LOG_FILE="/__slash/software/pillar/observe/logs/profile-switch.log"

if [ -z "$1" ]; then
    echo "Usage: profile-switch <profile>"
    echo "Available profiles:"
    ls -1 "$PROFILE_DIR" | sed 's/.yaml//'
    exit 1
fi

PROFILE="$1"
PROFILE_FILE="$PROFILE_DIR/$PROFILE.yaml"

if [ ! -f "$PROFILE_FILE" ]; then
    echo "ERROR: Profile '$PROFILE' not found"
    exit 1
fi

echo "[$(date)] Switching to profile: $PROFILE" | tee -a "$LOG_FILE"

# Update symlink
ln -sf "profiles/$PROFILE.yaml" "$ACTIVE_LINK"

# Sync packages
echo "Synchronizing packages..." | tee -a "$LOG_FILE"
/__slash/software/pillar/manage/package-sync

echo "[$(date)] Profile switch complete: $PROFILE" | tee -a "$LOG_FILE"
echo "Active profile: $PROFILE"
EOF

chmod +x /__slash/software/pillar/manage/profile-switch

# Test it
/__slash/software/pillar/manage/profile-switch home
```

**BYTE Response:**
```
Profile switching operational.

Try it:
  profile-switch work   # Loads dev tools
  profile-switch travel # Loads minimal secure
  profile-switch home   # Loads everything

Each switch = deterministic environment.
Logged. Reproducible. Predictable.

You now have context-aware computing.

- BYTE
```

**Achievement:** "Context Switcher" - Built profile switching system

**Skills Taught:**
- Script argument handling
- State management
- System reconfiguration
- Automated workflows

---

## Quest 17: Cross-Distro Test
**Objective:** Prove /__slash works on Ubuntu, Alpine, RHEL

**BYTE Briefing:**
```
Ultimate test: Cross-distro portability.

Take your /__slash.
Deploy on three different distros:
- Ubuntu (apt)
- Alpine (apk)
- RHEL/Rocky (dnf)

Same /__slash.
Same profiles.
Same middleware.

Only difference: Middleware detects package manager.

Prove it works.

- BYTE
```

**Tasks:**
```bash
# On current system
cd /
sudo tar -czf /tmp/deck-transfer.tar.gz __slash

# Test on Ubuntu container
docker run -it ubuntu:latest bash
# Inside container:
cd /
tar -xzf /tmp/deck-transfer.tar.gz
/__slash/software/pillar/manage/package-sync
# Should detect apt, install packages

# Test on Alpine container
docker run -it alpine:latest sh
# Inside container:
cd /
tar -xzf /tmp/deck-transfer.tar.gz
apk add bash
/__slash/software/pillar/manage/package-sync
# Should detect apk, install packages

# Test on Rocky Linux container
docker run -it rockylinux:9 bash
# Inside container:
cd /
tar -xzf /tmp/deck-transfer.tar.gz
/__slash/software/pillar/manage/package-sync
# Should detect dnf, install packages
```

**BYTE Response:**
```
Same /__slash.
Three different distros.
Identical environment.

That's the promise of DECK:
Write once. Deploy anywhere.

Middleware adapts to the distro.
Your environment stays consistent.

This is TRUE portability.

- BYTE
```

**Achievement:** "Distro Agnostic" - Deployed /__slash across multiple distros

**Skills Taught:**
- Cross-distro compatibility
- Package manager abstraction
- Portable environment design

---

## Quest 18: Vault Creation
**Objective:** Create encrypted secrets storage

**BYTE Briefing:**
```
You have /__slash/deck/$USER/vault

Time to use it.

Encrypt sensitive data:
- Passwords
- SSH keys
- API tokens
- Private documents

Tool: GPG

Encrypt files into vault.
Never commit unencrypted secrets.

- BYTE
```

**Tasks:**
```bash
# Generate GPG key if needed
gpg --gen-key
# Follow prompts

# Create secret file
cat > /tmp/secret.txt << 'EOF'
API_KEY=sk-1234567890abcdef
DATABASE_PASSWORD=super_secret_pass
SSH_PASSPHRASE=my_ssh_key_pass
EOF

# Encrypt to vault
gpg --encrypt --recipient your@email.com \
    --output /__slash/deck/$USER/vault/secrets.gpg \
    /tmp/secret.txt

# Delete plaintext
shred -u /tmp/secret.txt

# Decrypt when needed
gpg --decrypt /__slash/deck/$USER/vault/secrets.gpg

# Verify
ls -la /__slash/deck/$USER/vault/
```

**BYTE Response:**
```
Vault operational.

Secrets encrypted.
Plaintext destroyed.

Now your /__slash tarball is SAFE to transfer.
Encrypted secrets travel with you.

Only you (with GPG key) can decrypt.

This is data sovereignty.

- BYTE
```

**Achievement:** "Vault Keeper" - Created encrypted secrets storage

**Skills Taught:**
- GPG encryption
- Secret management
- Secure file handling
- Data sovereignty

---

# GOLD TIER COMPLETION

**BYTE Summary:**
```
Gold complete.

You achieved:
- A/B profile switching (context-aware computing)
- Cross-distro portability (Ubuntu, Alpine, RHEL)
- Encrypted vault (secret management)

Your /__slash is now:
- Owned (you control every byte)
- Portable (tar + extract works anywhere)
- Deterministic (YAML declares exact state)
- Secure (vault protects secrets)
- Flexible (profiles for different contexts)

This is digital sovereignty.

Next tier: Share it. Teach it. Contribute.

- BYTE
```

**Stats:**
- Profiles created: 3+
- Distros tested: 3+
- Secrets encrypted: 1+
- True portability: ACHIEVED

---

# PLATINUM TIER: Mastery & Contribution
**Theme:** Share knowledge, build community, achieve independence

## Quest 19: Create Your Own Profile
**Objective:** Design a custom profile for your needs

**BYTE Briefing:**
```
You've used my profiles.
Now build YOURS.

Design a profile that reflects:
- Your workflow
- Your tools
- Your values

Share it with the community.
Let others learn from your choices.

- BYTE
```

**Tasks:**
```bash
# Create your unique profile
cat > /__slash/software/pillar/resolve/profiles/$(whoami).yaml << EOF
name: $(whoami)
description: My personal DECK environment

packages:
  # Add your essential tools

configs:
  # Your preferences

philosophy: |
  # Why you built it this way

created: $(date +%Y-%m-%d)
creator: $(whoami)
EOF

# Document it
cat > /__slash/deck/$USER/MY_PROFILE.md << 'EOF'
# My DECK Profile

## Philosophy

[Why I built my environment this way]

## Tools

[What I chose and why]

## Sharing

To use my profile:
1. tar -czf my-deck.tar.gz /__slash
2. Extract on your system
3. profile-switch $(whoami)

EOF
```

**Achievement:** "Profile Creator" - Designed custom environment profile

---

## Quest 20: The Transfer Challenge
**Objective:** Share /__slash with another student

**BYTE Briefing:**
```
Final test.

Find another DECK student.
Share your /__slash.

They load it on THEIR system.
Different hardware. Different distro.

Does it work?

If yes: You've proven true portability.

- BYTE
```

**Tasks:**
```bash
# Package your /__slash
cd /
tar -czf ~/deck-$(whoami).tar.gz __slash

# Share with peer (via git, rsync, USB, etc)

# Peer extracts and tests:
# tar -xzf deck-$(whoami).tar.gz -C /
# profile-switch $(whoami)
# Verify environment matches

# Document results
cat > /__slash/deck/$USER/TRANSFER_LOG.md << 'EOF'
# Transfer Log

Date: $(date)
From: $(hostname)
To: [peer hostname]

Result: [SUCCESS/FAILURE]
Notes: [What worked, what didn't]
EOF
```

**Achievement:** "Knowledge Sharer" - Transferred environment to peer

---

## Quest 21: Contribute to DECK
**Objective:** Create a quest for future learners

**BYTE Briefing:**
```
You learned from DECK Adventure.
Now teach others.

Create a new quest.
Document a challenge you solved.
Share a technique you discovered.

Add it to:
/__slash/deck/$USER/quests/my-quest.md

Format it like the quests you completed.
Make it educational. Make it practical.

You're not just a user anymore.
You're a builder.

- BYTE
```

**Tasks:**
```bash
mkdir -p /__slash/deck/$USER/quests

cat > /__slash/deck/$USER/quests/my-quest.md << 'EOF'
# Quest: [Your Quest Name]

**Objective:** [What this teaches]

**BYTE Briefing:**
```
[Narrative introduction]
```

**Tasks:**
```bash
[Step-by-step commands]
```

**Skills Taught:**
- [Skill 1]
- [Skill 2]

**Achievement:** "[Name]" - [Description]
EOF
```

**Achievement:** "Quest Master" - Created content for future learners

---

# PLATINUM TIER COMPLETION

**BYTE Final Message:**
```
Platinum achieved.

You didn't just learn DECK.
You BECAME DECK.

You understand:
- Ownership over convenience
- Portability over lock-in
- Determinism over chaos
- Sovereignty over dependency

You can:
- Build /__slash from scratch
- Transfer environments across systems
- Switch contexts with profiles
- Encrypt and protect your data
- Share knowledge with others

Most importantly:
You think differently now.

When you see /usr/bin, you ask: "Why scattered?"
When you see apt install, you ask: "Do I own this?"
When you see ~/.config, you ask: "Is this really mine?"

You question the defaults.
You demand better.
You build better.

That's the DECK mindset.

Welcome to digital sovereignty.

- BYTE
```

**Final Stats:**
- Quests completed: 21
- Systems mastered: Multiple
- Environments transferred: Multiple
- Students taught: 1+
- True sovereignty: ACHIEVED

---

# Appendix: Quick Reference

## Essential Commands

```bash
# Navigation
deck              # Go to your home
pillar            # Go to middleware
legacy            # Access real / (careful)

# Package Management
profile-switch <name>     # Switch environment profile
package-sync              # Sync packages from manifest

# Transfer
cd / && tar -czf /tmp/my-deck.tar.gz __slash   # Backup
tar -xzf /tmp/my-deck.tar.gz -C /              # Restore

# Vault
gpg --encrypt --recipient you@email.com -o /__slash/deck/$USER/vault/file.gpg file
gpg --decrypt /__slash/deck/$USER/vault/file.gpg
```

## Directory Structure

```
/__slash/
├── physical/         # Hardware layer
│   ├── dev/          # Devices (bind mount of /dev)
│   ├── volumes/      # Mount points
│   └── core/         # Hardware info
│
├── software/         # Software layer
│   ├── apps/         # Binaries (replaces /bin, /usr/bin, /opt)
│   ├── libraries/    # Shared libraries (replaces /lib, /usr/lib)
│   ├── services/     # System services (replaces /etc)
│   └── pillar/       # Middleware
│       ├── resolve/  # Declarations (packages, services, mounts)
│       ├── manage/   # Scripts (package-sync, profile-switch)
│       ├── observe/  # Logs and state
│       └── stash/    # Temp files
│
└── deck/             # Userspace
    └── $USER/        # Your home (replaces /home/$USER)
        ├── projects/
        ├── vault/
        ├── configs/
        ├── media/
        └── scratch/
```

## Philosophy Reminders

> "You don't own software installed by package managers. You own software in /__slash."

> "Transfer is tar. Reproduction is YAML. Both are valid."

> "FHS is a compatibility shim. /__slash is reality."

> "Profiles enable context. Contexts enable sovereignty."

> "Share your /__slash. Teach others. Build community."

---

**DECK Adventure v2.0**
*From Scattered Chaos to True Ownership*

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude <noreply@anthropic.com>
