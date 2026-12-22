#!/usr/bin/env bash
# Fork the Claude Code session running in the active kitty window into a split
# beside it, without asking the model anything. Pressing it inside a fork forks
# that fork, so side threads can nest.
#
# Bound in kitty.conf with remote_control_script, so kitty runs it with
# KITTY_LISTEN_ON set. It finds the session through ~/.claude/sessions/<pid>.json,
# which Claude Code writes for each running session. That file is undocumented,
# so if an update changes it, this script stops with a notification instead of
# forking the wrong session.
set -euo pipefail

# kitty started from the Dock or Spotlight gets only the minimal macOS PATH.
# Append the usual homes of kitty and claude, so your own PATH still wins.
export PATH="$PATH:/Applications/kitty.app/Contents/MacOS:/opt/homebrew/bin:$HOME/.local/bin"

fail() {
  echo "claude-fork: $1" >&2
  # A keybinding has no terminal to print to, so also show a macOS notification.
  /usr/bin/osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "Claude fork"' -e 'end run' "$1" 2>/dev/null || true
  exit 1
}

claude_bin="$(command -v claude)" || fail "could not find the claude command"
windows="$(kitty @ ls 2>&1)" || fail "kitty remote control failed: $windows"

# Print "<window id> <session id> <session cwd>" for the active window, or fail.
found="$(printf '%s' "$windows" | /usr/bin/python3 -c '
import glob, json, os, sys

home = os.path.expanduser("~/.claude")
sessions = os.path.join(home, "sessions")

def has_transcript(session_id):
    return bool(glob.glob(os.path.join(home, "projects", "*", session_id + ".jsonl")))

def is_claude(cmdline):
    # Guards against a stale record left by a crash whose PID was reused.
    return any(os.path.basename(arg) == "claude" for arg in cmdline[:2])

def resumed_id(cmdline):
    for i, arg in enumerate(cmdline):
        if arg in ("--resume", "-r") and i + 1 < len(cmdline):
            return cmdline[i + 1]
        if arg.startswith("--resume="):
            return arg.split("=", 1)[1]
    return None

def resumable_id(info, cmdline):
    # A fork writes no transcript until its first message, so it cannot be
    # resumed yet. Its history is still identical to the session it was
    # resumed from, which is named on its command line.
    if has_transcript(info["sessionId"]):
        return info["sessionId"]
    parent = resumed_id(cmdline)
    if parent and has_transcript(parent):
        return parent
    sys.exit("this session has no saved messages yet, so there is nothing to fork")

def find():
    for os_win in json.load(sys.stdin):
        if not os_win.get("is_active"):
            continue
        for tab in os_win["tabs"]:
            if not tab.get("is_active"):
                continue
            for win in tab["windows"]:
                if not win.get("is_active"):
                    continue
                for proc in win.get("foreground_processes", []):
                    path = os.path.join(sessions, str(proc["pid"]) + ".json")
                    if os.path.exists(path) and is_claude(proc["cmdline"]):
                        with open(path) as f:
                            info = json.load(f)
                        return win["id"], resumable_id(info, proc["cmdline"]), info["cwd"]
                sys.exit("no Claude Code session is running in the active window")
    sys.exit("could not find the active kitty window")

try:
    print(*find())
except (ValueError, KeyError, TypeError, OSError) as e:
    sys.exit("unexpected kitty or Claude Code data (%s: %s)" % (type(e).__name__, e))
' 2>&1)" || fail "$found"

read -r window_id session_id session_cwd <<<"$found"

# Open the fork in a vertical split beside the window. The cwd must be the
# session's own folder, because claude --resume looks the session up by
# project directory.
#
# The split closes by itself when claude exits cleanly (/exit). If claude exits
# with an error, the wrapper keeps the split open so the error can be read.
# Inside sh -c, $0 is the claude path and $1 the session id.
kitty @ launch \
  --type=window \
  --match "id:$window_id" \
  --next-to "id:$window_id" \
  --location=vsplit \
  --cwd "$session_cwd" \
  --title "fork" \
  /bin/sh -c '"$0" --resume "$1" --fork-session || { status=$?; printf "\nclaude exited with status %s. Press Enter to close.\n" "$status"; read -r _; }' \
  "$claude_bin" "$session_id" >/dev/null
