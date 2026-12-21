"""Register the daily reminder without changing hook trust or other hooks."""

import json
import os
import shlex
import sys
from pathlib import Path

review = Path(__file__).resolve().parents[1] / "hooks/review.py"
command = f"python3 {shlex.quote(str(review))}"


def configure(path, enable):
    data = json.loads(path.read_text()) if path.exists() else {}
    hooks = data.setdefault("hooks", {})
    groups = hooks.setdefault("SessionStart", [])
    for group in list(groups):
        handlers = group["hooks"]
        remaining = [h for h in handlers if h.get("command") != command]
        if len(remaining) != len(handlers):
            if remaining:
                group["hooks"] = remaining
            else:
                groups.remove(group)
    if enable:
        groups.append(
            {
                "matcher": "startup|resume",
                "hooks": [{"type": "command", "command": command, "timeout": 10}],
            }
        )
    if not groups:
        del hooks["SessionStart"]
    if not hooks:
        del data["hooks"]
    if data or path.exists():
        path.parent.mkdir(exist_ok=True, parents=True)
        path.write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    if sys.argv[1:] not in (["add"], ["remove"]):
        sys.exit("Usage: python3 tools/codex_reminder.py add|remove")
    home = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex")
    configure(home / "hooks.json", sys.argv[1] == "add")
    if sys.argv[1] == "add":
        print("Review and trust the daily reminder in Codex hook settings.")
