#!/usr/bin/env python3
"""
BYTE Wrapper - Context-aware LLM assistant
Injects game state from daemon into BYTE prompts
"""

import json
import os
import sys
import subprocess
from pathlib import Path

STATE_FILE = Path("/persistent/deck_state.json")


def load_state():
    """Load game state from daemon"""
    if STATE_FILE.exists():
        try:
            with open(STATE_FILE) as f:
                return json.load(f)
        except json.JSONDecodeError:
            return default_state()
    return default_state()


def default_state():
    """Default state if file doesn't exist"""
    return {
        "player": {
            "tier": "bronze",
            "current_objective": "explore"
        },
        "achievements": []
    }


def build_context_prompt():
    """Build context injection for BYTE"""
    state = load_state()
    pwd = os.getcwd()

    tier = state.get("player", {}).get("tier", "bronze")
    objective = state.get("player", {}).get("current_objective", "explore")
    achievements = len(state.get("achievements", []))

    # Get recent achievements
    recent_achievements = []
    for ach in state.get("achievements", [])[-3:]:  # Last 3
        recent_achievements.append(ach.get("title", "Unknown"))

    context = f"""Context: Player is {tier.upper()} tier.
Current directory: {pwd}
Current objective: {objective}
Achievements unlocked: {achievements}"""

    if recent_achievements:
        context += f"\nRecent achievements: {', '.join(recent_achievements)}"

    return context


def main():
    """Main entry point"""
    if len(sys.argv) < 2:
        print("Usage: byte <question>")
        print("Example: byte 'How do I list files?'")
        return

    # Get user query
    query = " ".join(sys.argv[1:])

    # Build full prompt with context
    context = build_context_prompt()
    full_prompt = f"{context}\n\nQuestion: {query}"

    # Call aichat with BYTE role
    try:
        subprocess.run(
            ["aichat", "--role", "byte"],
            input=full_prompt,
            text=True,
            check=True
        )
    except subprocess.CalledProcessError as e:
        print(f"Error calling aichat: {e}")
    except FileNotFoundError:
        print("Error: aichat not found. Install with: cargo install aichat")


if __name__ == "__main__":
    main()
