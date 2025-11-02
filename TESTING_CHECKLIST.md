# DECK Adventure - Testing Checklist

Use this checklist to verify DECK Adventure installation and functionality on fresh VMs.

---

## Pre-Installation Tests

### System Requirements

- [ ] OS: Linux distribution with kernel 3.8+ (for inotify)
- [ ] Python: Version 3.8 or higher installed
- [ ] Root Access: Can run `sudo` or logged in as root
- [ ] Internet: Active network connection
- [ ] Disk Space: At least 2 GB free
- [ ] Memory: At least 512 MB RAM available

### Package Manager Detection

```bash
# Test package manager availability
command -v apk && echo "Alpine (apk)"
command -v apt && echo "Debian/Ubuntu (apt)"
command -v dnf && echo "Fedora/RHEL (dnf)"
command -v yum && echo "CentOS/RHEL (yum)"
```

### Init System Detection

```bash
# Test init system
[ -d /run/systemd/system ] && echo "systemd"
[ -f /sbin/openrc ] && echo "OpenRC"
ps -p 1 -o comm=
```

---

## Installation Tests

### Run Installer

```bash
cd deck-adventure
sudo bash install.sh
```

**Expected Output:**
- [ ] System detection displays correctly
- [ ] All dependencies install without errors
- [ ] aichat downloads and installs
- [ ] User `stranger` is created
- [ ] Daemon service starts successfully
- [ ] Verification checks pass

### Installation Verification

**1. Check Daemon Status**

systemd:
```bash
sudo systemctl status deck-daemon
# Expected: "active (running)"
```

OpenRC:
```bash
sudo rc-service deck-daemon status
# Expected: "started"
```

Manual:
```bash
ps aux | grep deck-daemon | grep -v grep
# Expected: Process running as root
```

**2. Check Files Deployed**

```bash
# Binaries
ls -la /usr/local/bin/deck-daemon
ls -la /usr/local/bin/byte
ls -la /usr/local/bin/aichat

# Expected: All executable, owned by root
```

```bash
# User home
ls -la /home/stranger/
# Expected: .zshrc, .zsh/, .config/

# Config
ls -la /home/stranger/.config/aichat/
# Expected: config.yaml, roles/byte.md
```

**3. Check Directories**

```bash
ls -ld /persistent
ls -ld /var/log/deck
# Expected: Both exist, owned by root, 755 permissions
```

**4. Check User**

```bash
id stranger
# Expected: User exists with zsh shell

grep stranger /etc/passwd
# Expected: stranger:x:...:...::/home/stranger:/bin/zsh
```

**5. Check Logs**

```bash
tail -20 /var/log/deck/daemon.log
# Expected: Daemon startup messages, no errors
```

---

## Functionality Tests

### Test 1: User Login

```bash
su - stranger
```

**Expected Output:**
- [ ] Welcome banner displays
- [ ] Current tier shows (BRONZE)
- [ ] Prompt format: `[BRONZE] stranger@deck:~->`
- [ ] ZSH loads without errors

### Test 2: Built-in Aliases

```bash
# Test each alias
tier
# Expected: "bronze"

objectives
# Expected: Error or response from byte (needs LM Studio)

progress
# Expected: JSON output showing game state
```

### Test 3: File Creation Detection

```bash
# Create a test file
echo "test content" > test_file.txt
sleep 3

# Check if daemon tracked it
jq '.stats.files_created | length' /persistent/deck_state.json
# Expected: Number increases
```

### Test 4: Permission Change Detection

```bash
# Create file with bad permissions
echo "secret" > secret.txt
chmod 777 secret.txt

# Fix permissions
chmod 600 secret.txt
sleep 3

# Check if tracked
jq '.stats.permissions_changed | length' /persistent/deck_state.json
# Expected: Number increases

# Check for achievement
jq '.achievements | map(.title)' /persistent/deck_state.json
# Expected: "Permission Guardian" appears
```

### Test 5: Script Creation Achievement

```bash
echo '#!/bin/bash' > test_script.sh
chmod +x test_script.sh
sleep 3

# Check achievements
jq '.achievements[] | select(.id == "first_script")' /persistent/deck_state.json
# Expected: Script Architect achievement
```

### Test 6: Backup File Detection

```bash
cp test_file.txt test_file.txt.backup
sleep 3

# Check achievements
jq '.achievements[] | select(.id == "first_backup")' /persistent/deck_state.json
# Expected: File Guardian achievement
```

### Test 7: ZSH Plugins

```bash
# Test autosuggestions - type a command you've used before
# Expected: Grey suggestion appears

# Test syntax highlighting - type a command
ls
# Expected: Command shows in green (valid)

invalid_command
# Expected: Command shows in red (invalid)

# Test completions
cd /u<TAB>
# Expected: Completion menu appears
```

### Test 8: Daemon Restart Persistence

```bash
# Note current achievement count
achievement_count=$(jq '.achievements | length' /persistent/deck_state.json)
echo "Current achievements: $achievement_count"

# Restart daemon
exit  # Exit to root
sudo systemctl restart deck-daemon  # or rc-service
sleep 2

# Check state persisted
su - stranger
new_count=$(jq '.achievements | length' /persistent/deck_state.json)
echo "After restart: $new_count"
# Expected: Counts match
```

---

## BYTE (LLM) Tests

**Prerequisites:**
- LM Studio running on accessible host
- Model loaded (qwen3-vl-8b or similar)
- Config updated with correct IP

### Test 1: Network Connectivity

```bash
# From stranger user
curl http://YOUR_LM_STUDIO_IP:11433/v1/models
# Expected: JSON response with model list
```

### Test 2: aichat Direct Test

```bash
aichat --model lmstudio:qwen/qwen3-vl-8b "What is 2+2?"
# Expected: Response from LLM
```

### Test 3: BYTE Wrapper

```bash
byte "test"
# Expected: Response in BYTE's voice with game context
```

### Test 4: Context Awareness

```bash
byte "What tier am I in?"
# Expected: Response mentions "Bronze"

byte "What achievements have I unlocked?"
# Expected: Lists current achievements
```

---

## Service Management Tests

### systemd Tests

```bash
# Status
sudo systemctl status deck-daemon
# Expected: active (running)

# Stop
sudo systemctl stop deck-daemon
sleep 1
ps aux | grep deck-daemon | grep -v grep
# Expected: No process

# Start
sudo systemctl start deck-daemon
sleep 2
ps aux | grep deck-daemon | grep -v grep
# Expected: Process running

# Restart
sudo systemctl restart deck-daemon
# Expected: Success

# Logs
sudo journalctl -u deck-daemon -n 20 --no-pager
# Expected: Recent log entries

# Boot persistence
sudo systemctl is-enabled deck-daemon
# Expected: enabled
```

### OpenRC Tests

```bash
# Status
sudo rc-service deck-daemon status
# Expected: started

# Stop
sudo rc-service deck-daemon stop
ps aux | grep deck-daemon | grep -v grep
# Expected: No process

# Start
sudo rc-service deck-daemon start
ps aux | grep deck-daemon | grep -v grep
# Expected: Process running

# Restart
sudo rc-service deck-daemon restart
# Expected: Success

# Boot persistence
rc-update show | grep deck-daemon
# Expected: Listed in default runlevel
```

---

## Error Handling Tests

### Test 1: Corrupted State File

```bash
# Corrupt state file
sudo sh -c 'echo "invalid json" > /persistent/deck_state.json'

# Restart daemon
sudo systemctl restart deck-daemon

# Check logs
tail -20 /var/log/deck/daemon.log
# Expected: Warning about corruption, new state created

# Verify new state
jq . /persistent/deck_state.json
# Expected: Valid JSON with default state
```

### Test 2: Missing Directories

```bash
# Remove directories
sudo rm -rf /persistent
sudo systemctl restart deck-daemon

# Check if recreated
ls -ld /persistent
# Expected: Directory exists
```

### Test 3: Permission Issues

```bash
# Remove stranger permissions
sudo chmod 000 /home/stranger
sleep 2

# Check daemon logs
tail -20 /var/log/deck/daemon.log
# Expected: Permission errors logged, daemon still running

# Fix
sudo chmod 755 /home/stranger
```

---

## Performance Tests

### Test 1: CPU Usage

```bash
# Check daemon CPU usage
ps aux | grep deck-daemon | grep -v grep
# Expected: Low CPU % (<5%)
```

### Test 2: Memory Usage

```bash
# Check daemon memory
ps aux | grep deck-daemon | awk '{print $6}'
# Expected: < 50MB
```

### Test 3: Response Time

```bash
# Create file and time until tracked
time sh -c 'echo test > perf_test.txt && while [ $(jq ".stats.files_created | map(select(contains(\"perf_test\"))) | length" /persistent/deck_state.json) -eq 0 ]; do sleep 0.1; done'
# Expected: < 3 seconds
```

---

## Uninstallation Tests

### Run Uninstaller

```bash
cd deck-adventure
sudo bash uninstall.sh
```

**Type "yes" to confirm**

### Verify Removal

```bash
# Check daemon stopped
ps aux | grep deck-daemon | grep -v grep
# Expected: No process

# Check service removed
sudo systemctl status deck-daemon 2>&1 | grep "could not be found"
# or
sudo rc-service deck-daemon status 2>&1 | grep "does not exist"
# Expected: Service not found

# Check user removed
id stranger
# Expected: "no such user"

# Check files removed
ls /usr/local/bin/deck-daemon
ls /usr/local/bin/byte
# Expected: No such file or directory

ls -d /persistent
ls -d /var/log/deck
# Expected: No such file or directory
```

---

## Distribution-Specific Tests

### Alpine Linux

```bash
# Package manager
apk info python3 zsh jq
# Expected: All installed

# Init system
rc-update show | grep deck-daemon
# Expected: Listed (before uninstall)

# User shell
grep stranger /etc/passwd | grep zsh
# Expected: Match found
```

### Ubuntu/Debian

```bash
# Package manager
dpkg -l | grep -E "python3|zsh|jq"
# Expected: All installed

# Init system
systemctl list-unit-files | grep deck-daemon
# Expected: Listed (before uninstall)
```

### RHEL/Rocky/Fedora

```bash
# Package manager
rpm -qa | grep -E "python3|zsh|jq"
# Expected: All installed

# SELinux (if enabled)
sudo ausearch -m avc -ts recent | grep deck-daemon
# Expected: No denials (or you need to adjust policy)
```

---

## Regression Tests

Run these after any code changes:

### Daemon Functionality
- [ ] File creation detection
- [ ] File modification detection
- [ ] Permission change detection
- [ ] Achievement unlocking
- [ ] Notification system
- [ ] State persistence

### BYTE Integration
- [ ] Context injection
- [ ] Game state reading
- [ ] Tier awareness
- [ ] Achievement awareness

### ZSH Environment
- [ ] Plugin loading
- [ ] Prompt display
- [ ] Alias functionality
- [ ] Color output

### Service Management
- [ ] Start/Stop/Restart
- [ ] Auto-start on boot
- [ ] Log rotation
- [ ] Resource limits

---

## Sign-Off Checklist

Before declaring a release ready:

- [ ] All installation tests pass on Alpine
- [ ] All installation tests pass on Ubuntu
- [ ] All installation tests pass on RHEL/Rocky
- [ ] All functionality tests pass
- [ ] BYTE integration works
- [ ] Service management works
- [ ] Uninstallation is clean
- [ ] Documentation is accurate
- [ ] No memory leaks observed
- [ ] Performance is acceptable

---

## Test Report Template

```
DECK Adventure Test Report
Date: YYYY-MM-DD
Tester: [Name]
Environment: [OS Name + Version]
Init System: [systemd/OpenRC]

INSTALLATION: [PASS/FAIL]
- System Detection: [✓/✗]
- Dependency Install: [✓/✗]
- Service Setup: [✓/✗]

FUNCTIONALITY: [PASS/FAIL]
- File Detection: [✓/✗]
- Permission Tracking: [✓/✗]
- Achievements: [✓/✗]
- BYTE Integration: [✓/✗]

SERVICE MANAGEMENT: [PASS/FAIL]
- Start/Stop: [✓/✗]
- Logs: [✓/✗]
- Auto-start: [✓/✗]

UNINSTALLATION: [PASS/FAIL]
- Clean Removal: [✓/✗]

OVERALL: [PASS/FAIL]

Notes:
[Any issues or observations]
```

---

**Ready to test? Follow this checklist systematically and report any failures!**
