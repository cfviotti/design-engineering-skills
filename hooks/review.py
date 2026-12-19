"""One local review notification per calendar day, shared by Claude Code and Codex."""

import datetime
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
THRESHOLD = 24


def counts(root):
    tool = root / "tools/inbox.py"
    if tool.is_file():
        result = subprocess.check_output(
            [sys.executable, str(tool), "ready"], text=True, timeout=4
        )
        design, engineering = map(int, result.split()[:2])
    else:
        # Older installations count every waiting item.
        notes = [path.read_text() for path in (root / "learn/inbox").glob("*.md")]
        design, engineering = (
            sum(f"lens: {lens}" in note for note in notes)
            for lens in ("design", "engineering")
        )
    comms = root.parent / "communication-skills/.local/learning/inbox"
    writing = 0
    for path in comms.glob("*.json"):
        try:
            writing += json.loads(path.read_text()).get("ready") is True
        except (ValueError, OSError, AttributeError):
            continue
    return design, engineering, writing


def reminder(root, event, day):
    if event.get("source") not in ("startup", "resume") or event.get("agent_id"):
        return None
    if os.environ.get("LEARN_SWEEP") or os.environ.get("CLAUDE_CODE_ENTRYPOINT") in (
        "sdk-cli",
        "sdk-js",
        "sdk-py",
    ):
        return None
    state = root / ".learn-state"
    stamp = state / f"review-{day.isoformat()}"
    if stamp.exists():
        return None
    totals = counts(root)
    if sum(totals) < THRESHOLD:
        return None
    labels = ("design", "engineering", "writing")
    commands = ("design-eng:learn-taste", "design-eng:learn-standards", "comms:learn")
    details = ", ".join(f"{n} {label}" for n, label in zip(totals, labels) if n)
    choices = ", ".join(cmd for n, cmd in zip(totals, commands) if n)
    state.mkdir(mode=0o700, exist_ok=True)
    try:
        stamp.touch(exist_ok=False)
    except FileExistsError:
        return None
    return f"Preferences to review: {details}. Use {choices}."


def main():
    output = {}
    if len(sys.argv) > 1:
        output["hookSpecificOutput"] = {
            "hookEventName": "SessionStart",
            "additionalContext": sys.argv[1],
        }
    try:
        event = json.load(sys.stdin)
        message = reminder(ROOT, event, datetime.date.today())
        if message:
            output["systemMessage"] = message
    except (OSError, ValueError, AttributeError, subprocess.SubprocessError):
        # Optional notification failure must never prevent a session starting.
        pass
    if output:
        print(json.dumps(output))


if __name__ == "__main__":
    main()
