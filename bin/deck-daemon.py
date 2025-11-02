#!/usr/bin/env python3
"""
DECK Adventure Daemon
Watches filesystem and tracks player progress through RHCSA curriculum

Uses inotify for real-time file watching on Linux.
Falls back to polling on other platforms (macOS testing).
"""

import json
import os
import sys
import time
import platform
import pwd
import stat
from pathlib import Path
from datetime import datetime
from typing import Dict, List, Any

# Try to import inotify (Linux only)
try:
    from inotify_simple import INotify, flags
    HAS_INOTIFY = True
except ImportError:
    HAS_INOTIFY = False

# Configuration
WATCH_DIR = Path.cwd()  # Current directory for testing
STATE_FILE = Path("/persistent/deck_state.json")
HINT_FILE = Path("/tmp/deck_hint")


class DeckDaemon:
    """Core daemon for DECK Adventure progression tracking"""

    def __init__(self, watch_dir: Path = WATCH_DIR):
        self.watch_dir = watch_dir
        self.state = self.load_state()
        self.last_check = time.time()

        # Get UID/GID of watched directory owner for proper file permissions
        try:
            stat_info = os.stat(self.watch_dir)
            self.watch_uid = stat_info.st_uid
            self.watch_gid = stat_info.st_gid
        except (OSError, FileNotFoundError):
            # Fallback if we can't stat the directory
            self.watch_uid = None
            self.watch_gid = None

        print(f"[DECK Daemon] Starting...")
        print(f"[DECK Daemon] Watching: {self.watch_dir}")
        print(f"[DECK Daemon] State file: {STATE_FILE}")

    def load_state(self) -> Dict[str, Any]:
        """Load game state from JSON"""
        if STATE_FILE.exists():
            try:
                return json.loads(STATE_FILE.read_text())
            except json.JSONDecodeError:
                print(f"[WARN] Corrupted state file, creating fresh state")
                return self.initial_state()
        return self.initial_state()

    def initial_state(self) -> Dict[str, Any]:
        """Create initial game state"""
        return {
            "player": {
                "tier": "bronze",
                "handle": "stranger",
                "current_objective": "explore_filesystem",
                "started_at": datetime.now().isoformat()
            },
            "stats": {
                "directories_visited": [],
                "files_read": [],
                "files_created": [],
                "files_modified": [],
                "commands_used": [],
                "git_commits": 0,
                "backups_created": 0
            },
            "progression": {
                "bronze_complete": False,
                "silver_complete": False,
                "gold_complete": False,
                "current_chapter": 3,
                "labs_completed": []
            },
            "achievements": [],
            "events": []
        }

    def save_state(self):
        """Save state to JSON"""
        STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
        STATE_FILE.write_text(json.dumps(self.state, indent=2))

    def track_file_created(self, path: Path):
        """Track when player creates a file"""
        path_str = str(path)

        # Don't track state file changes
        if path_str == str(STATE_FILE):
            return

        # Add to stats if not already tracked
        if path_str not in self.state["stats"]["files_created"]:
            self.state["stats"]["files_created"].append(path_str)
            self.log_event(f"File created: {path.name}")

            # Check for special files
            self.check_file_triggers(path)

    def track_file_modified(self, path: Path):
        """Track when player modifies a file"""
        path_str = str(path)

        if path_str not in self.state["stats"]["files_modified"]:
            self.state["stats"]["files_modified"].append(path_str)
            self.log_event(f"File modified: {path.name}")

    def track_file_read(self, path: Path):
        """Track when player reads a file"""
        path_str = str(path)

        if path_str not in self.state["stats"]["files_read"]:
            self.state["stats"]["files_read"].append(path_str)
            self.log_event(f"File read: {path.name}")

    def track_permissions_changed(self, path: Path):
        """Track when player changes file permissions"""
        path_str = str(path)

        # Initialize permissions_changed list if it doesn't exist
        if "permissions_changed" not in self.state["stats"]:
            self.state["stats"]["permissions_changed"] = []

        if path_str not in self.state["stats"]["permissions_changed"]:
            self.state["stats"]["permissions_changed"].append(path_str)
            self.log_event(f"Permissions changed: {path.name}")

            # Check if this triggers an achievement
            self.check_permissions_triggers(path)

    def check_permissions_triggers(self, path: Path):
        """Check if permission change triggers an achievement"""
        try:
            # Get file stats
            stat_info = os.stat(path)
            mode = stat.filemode(stat_info.st_mode)

            # Check if player fixed overly permissive files (777 -> something more restrictive)
            # We can't know the old perms, but we can reward setting secure permissions
            # Owner read/write, no execute, group/other have no write: rw-r--r-- or rw-------
            perms = stat_info.st_mode & 0o777

            # Reward if file is NOT world-writable (secure practice)
            if not (perms & 0o002):  # World-writable bit not set
                if not any(a["id"] == "permission_guardian" for a in self.state["achievements"]):
                    self.unlock_achievement(
                        achievement_id="permission_guardian",
                        title="Permission Guardian",
                        description="Set secure file permissions (non-world-writable)"
                    )
        except (OSError, FileNotFoundError):
            pass  # File might have been deleted

    def check_file_triggers(self, path: Path):
        """Check if file creation/modification triggers progression events"""

        # Backup file detection
        if ".backup" in path.name or ".bak" in path.name or "~" in path.name:
            self.on_backup_created(path)

        # Git repository detection
        if path.name == ".git" or ".git" in str(path):
            self.on_git_repo_created(path)

        # Script detection
        if path.suffix == ".sh" or path.suffix == ".py":
            self.on_script_created(path)

    def on_backup_created(self, path: Path):
        """Player created a backup file - first key learning moment"""
        # Check if this is their first backup
        if not any(a["id"] == "first_backup" for a in self.state["achievements"]):
            self.unlock_achievement(
                achievement_id="first_backup",
                title="File Guardian",
                description="Created your first backup file"
            )

            self.state["stats"]["backups_created"] += 1

            # Update objective
            if self.state["player"]["current_objective"] == "backup_bashrc":
                self.state["player"]["current_objective"] = "learn_permissions"
                self.notify_player("🎯 New objective: Learn about file permissions")
                self.spawn_permissions_tutorial()

    def on_git_repo_created(self, path: Path):
        """Player initialized a git repository"""
        if not any(a["id"] == "git_init" for a in self.state["achievements"]):
            self.unlock_achievement(
                achievement_id="git_init",
                title="Version Control Initiate",
                description="Initialized your first git repository"
            )

            self.state["stats"]["git_commits"] += 1

    def on_script_created(self, path: Path):
        """Player wrote a script"""
        if not any(a["id"] == "first_script" for a in self.state["achievements"]):
            self.unlock_achievement(
                achievement_id="first_script",
                title="Script Architect",
                description="Created your first shell script"
            )

    def unlock_achievement(self, achievement_id: str, title: str, description: str):
        """Unlock an achievement and notify player"""
        achievement = {
            "id": achievement_id,
            "title": title,
            "description": description,
            "timestamp": datetime.now().isoformat()
        }

        self.state["achievements"].append(achievement)
        self.log_event(f"Achievement unlocked: {title}")

        # Show to player
        self.notify_player(f"🎉 Achievement Unlocked: {title}")
        self.notify_player(f"   {description}")

    def spawn_permissions_tutorial(self):
        """Create tutorial file about permissions"""
        tutorial_dir = self.watch_dir / "tutorials"
        tutorial_dir.mkdir(exist_ok=True)

        tutorial_file = tutorial_dir / "permissions.txt"
        tutorial_file.write_text("""File Permissions Tutorial

Every file has permissions that control who can access it.

View permissions:
$ ls -l filename

Output: -rw-r--r--  1 user group  1234 Jan 1 12:00 filename

The first 10 characters show permissions:
-        = file type (- for file, d for directory)
rw-      = owner permissions (read, write, no execute)
r--      = group permissions (read only)
r--      = others permissions (read only)

Change permissions:
$ chmod 755 filename      # rwxr-xr-x (common for scripts)
$ chmod 644 filename      # rw-r--r-- (common for data files)
$ chmod u+x filename      # add execute for owner

Try it:
1. Create a script: echo '#!/bin/bash' > test.sh
2. Make it executable: chmod +x test.sh
3. Run it: ./test.sh

Type 'byte permissions' for more help.
        """)

        self.notify_player(f"📁 New tutorial: ~/tutorials/permissions.txt")

    def check_progression_triggers(self):
        """Check if player has met conditions for tier progression"""

        # Bronze → Silver progression
        if (
            not self.state["progression"]["bronze_complete"]
            and len(self.state["stats"]["directories_visited"]) >= 10
            and len(self.state["stats"]["files_read"]) >= 15
            and self.state["stats"]["backups_created"] >= 2
        ):
            self.complete_bronze_tier()

        # Silver → Gold progression
        if (
            not self.state["progression"]["silver_complete"]
            and self.state["progression"]["bronze_complete"]
            and self.state["stats"]["git_commits"] >= 5
            # Add more Silver tier requirements
        ):
            self.complete_silver_tier()

    def complete_bronze_tier(self):
        """Player completed Bronze tier"""
        self.state["progression"]["bronze_complete"] = True
        self.state["player"]["tier"] = "silver"

        self.unlock_achievement(
            achievement_id="bronze_complete",
            title="Bronze Tier Complete",
            description="Mastered basic file operations and navigation"
        )

        self.notify_player("🏆 BRONZE TIER COMPLETE!")
        self.notify_player("🔓 SILVER TIER UNLOCKED - Process management and services")

        # Spawn Silver tier content
        self.spawn_processes_tutorial()

    def complete_silver_tier(self):
        """Player completed Silver tier"""
        self.state["progression"]["silver_complete"] = True
        self.state["player"]["tier"] = "gold"

        self.unlock_achievement(
            achievement_id="silver_complete",
            title="Silver Tier Complete",
            description="Mastered process management and system services"
        )

        self.notify_player("🏆 SILVER TIER COMPLETE!")
        self.notify_player("🔓 GOLD TIER UNLOCKED - Storage and infrastructure")

    def spawn_processes_tutorial(self):
        """Create tutorial about process management for Silver tier"""
        tutorial_dir = self.watch_dir / "tutorials"
        tutorial_dir.mkdir(exist_ok=True)

        tutorial_file = tutorial_dir / "processes.txt"
        tutorial_file.write_text("""Process Management - Silver Tier

A process is a running program. The system tracks every process.

View processes:
$ ps aux              # all processes
$ ps -u $USER         # your processes
$ pgrep firefox       # find process by name

Monitor in real-time:
$ top                 # interactive monitor
$ htop                # better interface (if installed)

Control processes:
$ kill <PID>          # terminate process
$ kill -9 <PID>       # force kill
$ killall firefox     # kill all firefox processes

Background jobs:
$ command &           # run in background
$ jobs                # list background jobs
$ fg %1               # bring job 1 to foreground
$ bg %1               # resume job 1 in background

Try it:
1. Start a long-running process: sleep 100 &
2. Check it's running: jobs
3. Find its PID: pgrep sleep
4. Kill it: kill <PID>

Type 'byte processes' for more guidance.
        """)

        self.notify_player(f"📁 Silver Tier content: ~/tutorials/processes.txt")

    def notify_player(self, message: str):
        """Send notification to player via hint file"""
        HINT_FILE.write_text(message)

        # Set ownership to watched directory owner so user can delete it
        if self.watch_uid is not None and self.watch_gid is not None:
            try:
                os.chown(HINT_FILE, self.watch_uid, self.watch_gid)
            except (OSError, PermissionError):
                pass  # If we can't chown, at least the message was written

        print(f"[NOTIFY] {message}")

    def log_event(self, event: str):
        """Log an event to the state"""
        self.state["events"].append({
            "timestamp": datetime.now().isoformat(),
            "event": event
        })

    def scan_directory(self):
        """Periodic directory scan for changes (macOS prototype)"""
        # This is a simple polling approach for macOS testing
        # In Linux/Alpine, we'll use inotify for real-time events

        current_files = set()

        try:
            for item in self.watch_dir.rglob("*"):
                if item.is_file():
                    current_files.add(str(item))

                    # Track new files
                    if str(item) not in self.state["stats"]["files_created"]:
                        self.track_file_created(item)
        except PermissionError:
            pass  # Skip directories we can't access

    def run_inotify(self):
        """Run daemon in inotify mode (Linux) - real-time file watching"""
        if not HAS_INOTIFY:
            print("[ERROR] inotify not available. Install inotify-simple: pip3 install inotify-simple")
            sys.exit(1)

        print(f"[DECK Daemon] Running in inotify mode (real-time)")
        print(f"[DECK Daemon] Watching: {self.watch_dir}")
        print(f"[DECK Daemon] Press Ctrl+C to stop")

        # Create inotify instance
        inotify = INotify()
        watch_flags = flags.CREATE | flags.MODIFY | flags.MOVED_TO | flags.ATTRIB

        # Add watch on main directory and subdirectories
        watch_descriptors = {}

        def add_watch_recursive(path):
            """Recursively add watches to all directories"""
            try:
                wd = inotify.add_watch(str(path), watch_flags)
                watch_descriptors[wd] = path

                # Add watches to subdirectories
                for item in path.iterdir():
                    if item.is_dir() and not item.name.startswith('.'):
                        add_watch_recursive(item)
            except (PermissionError, OSError):
                pass  # Skip directories we can't access

        # Initial recursive watch setup
        add_watch_recursive(self.watch_dir)

        # Periodic save counter
        events_since_save = 0
        save_interval = 10  # Save every 10 events

        try:
            while True:
                # Read events (with timeout)
                events = inotify.read(timeout=1000)

                for event in events:
                    # Get the directory being watched
                    watch_path = watch_descriptors.get(event.wd)
                    if not watch_path:
                        continue

                    # Full path to the file
                    file_path = watch_path / event.name

                    # Track the event
                    if event.mask & flags.CREATE or event.mask & flags.MOVED_TO:
                        self.track_file_created(file_path)
                        events_since_save += 1

                        # If a new directory was created, add watch to it
                        if file_path.is_dir():
                            add_watch_recursive(file_path)

                    if event.mask & flags.MODIFY:
                        self.track_file_modified(file_path)
                        events_since_save += 1

                    if event.mask & flags.ATTRIB:
                        # File attributes changed (permissions, ownership, timestamps)
                        self.track_permissions_changed(file_path)
                        events_since_save += 1

                # Check progression periodically
                self.check_progression_triggers()

                # Save state periodically
                if events_since_save >= save_interval:
                    self.save_state()
                    events_since_save = 0

        except KeyboardInterrupt:
            print("\n[DECK Daemon] Shutting down...")
            self.save_state()
            print("[DECK Daemon] State saved. Goodbye.")

    def run_polling(self, interval: int = 2):
        """Run daemon in polling mode (fallback for macOS/non-Linux)"""
        print(f"[DECK Daemon] Running in polling mode (interval: {interval}s)")
        print(f"[DECK Daemon] Press Ctrl+C to stop")

        try:
            while True:
                # Scan for changes
                self.scan_directory()

                # Check for progression triggers
                self.check_progression_triggers()

                # Save state
                self.save_state()

                # Wait
                time.sleep(interval)

        except KeyboardInterrupt:
            print("\n[DECK Daemon] Shutting down...")
            self.save_state()
            print("[DECK Daemon] State saved. Goodbye.")


def main():
    """Main entry point"""
    import argparse

    parser = argparse.ArgumentParser(description="DECK Adventure Daemon")
    parser.add_argument(
        "--watch",
        type=Path,
        default=WATCH_DIR,
        help="Directory to watch (default: current directory)"
    )
    parser.add_argument(
        "--interval",
        type=int,
        default=2,
        help="Polling interval in seconds (default: 2)"
    )
    parser.add_argument(
        "--reset",
        action="store_true",
        help="Reset game state"
    )

    parser.add_argument(
        "--mode",
        choices=["auto", "inotify", "polling"],
        default="auto",
        help="Watching mode (default: auto - uses inotify on Linux, polling otherwise)"
    )

    args = parser.parse_args()

    if args.reset:
        if STATE_FILE.exists():
            STATE_FILE.unlink()
            print("[DECK Daemon] State reset complete")
        return

    daemon = DeckDaemon(watch_dir=args.watch)

    # Choose mode
    if args.mode == "auto":
        # Auto-detect based on platform
        if HAS_INOTIFY and platform.system() == "Linux":
            print("[DECK Daemon] Auto-detected Linux: using inotify mode")
            daemon.run_inotify()
        else:
            print(f"[DECK Daemon] Platform: {platform.system()} - using polling mode")
            daemon.run_polling(interval=args.interval)
    elif args.mode == "inotify":
        daemon.run_inotify()
    else:
        daemon.run_polling(interval=args.interval)


if __name__ == "__main__":
    main()
