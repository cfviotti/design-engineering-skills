#!/usr/bin/env python3
"""Build a digest of new user messages (with the agent turn before each) from
Claude Code and Codex transcripts, for the learn sweep.

  digest.py init                 mark every existing transcript as read (blank slate)
  digest.py build [--only PATH]  print the digest of unread text; write pending offsets
  digest.py commit               promote pending offsets after a successful sweep
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STATE = os.path.join(ROOT, ".learn-state")
OFFSETS = os.path.join(STATE, "offsets.json")
PENDING = os.path.join(STATE, "offsets.pending.json")
HOME = os.path.expanduser("~")
MAX_CHARS = 120_000
SWEEP_MARK = "LEARN-SWEEP"

AUTOMATED = re.compile(
    r"^\s*(<task-notification>|<command-|<local-command|\[SYSTEM NOTIFICATION|<side-sessions-event>|"
    r"<ci-monitor-event>|# AGENTS\.md instructions|<environment_context>|<user_instructions>|Caveat:)"
)
REMINDER = re.compile(r"<system-reminder>.*?</system-reminder>", re.S)


def transcripts():
    claude = glob.glob(os.path.join(HOME, ".claude/projects/*/*.jsonl"))
    codex = glob.glob(os.path.join(HOME, ".codex/sessions/*/*/*/rollout-*.jsonl"))
    return [("claude", p) for p in claude] + [("codex", p) for p in codex]


def load(path, default):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def save(path, data):
    os.makedirs(STATE, exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "w") as f:
        json.dump(data, f)
    os.replace(tmp, path)


def text_of(content, kinds):
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return "\n".join(b.get("text", "") for b in content if isinstance(b, dict) and b.get("type") in kinds)
    return ""


def clean_user(text):
    text = REMINDER.sub("", text).strip()
    if not text or AUTOMATED.match(text):
        return ""
    return text


def turns(tool, path, start):
    """Yield (agent_before, user_text) pairs from byte offset `start`; return the end offset."""
    out, last_agent = [], ""
    with open(path, "rb") as f:
        f.seek(start)
        data = f.read()
    end = start + len(data)
    if not data.endswith(b"\n"):
        cut = data.rfind(b"\n") + 1
        end, data = start + cut, data[:cut]
    for raw in data.splitlines():
        try:
            o = json.loads(raw)
        except ValueError:
            continue
        if tool == "claude":
            if o.get("isSidechain"):
                continue
            msg = o.get("message") or {}
            if o.get("type") == "assistant":
                t = text_of(msg.get("content"), {"text"}).strip()
                if t:
                    last_agent = t
            elif o.get("type") == "user":
                u = clean_user(text_of(msg.get("content"), {"text"}))
                if u:
                    out.append((last_agent, u))
        else:
            p = o.get("payload") or {}
            if o.get("type") != "response_item" or p.get("type") != "message":
                continue
            if p.get("role") == "assistant":
                t = text_of(p.get("content"), {"output_text"}).strip()
                if t:
                    last_agent = t
            elif p.get("role") == "user":
                u = clean_user(text_of(p.get("content"), {"input_text"}))
                if u:
                    out.append((last_agent, u))
    return out, end


def is_sweep_session(tool, path):
    pairs, _ = turns(tool, path, 0) if os.path.getsize(path) < 2_000_000 else ([], 0)
    return bool(pairs) and pairs[0][1].startswith(SWEEP_MARK)


def clip(s, n):
    return s if len(s) <= n else s[: n - 1] + "…"


def cmd_init():
    offsets = {p: os.path.getsize(p) for _, p in transcripts()}
    save(OFFSETS, offsets)
    print(f"marked {len(offsets)} transcripts as read")


def cmd_build(only):
    offsets = load(OFFSETS, None)
    if offsets is None:
        sys.exit("not initialised: run `digest.py init` first")
    pending, parts, size, deferred = dict(offsets), [], 0, 0
    items = [(t, p) for t, p in transcripts() if not only or os.path.abspath(p) == os.path.abspath(only)]
    items.sort(key=lambda tp: os.path.getmtime(tp[1]))
    for tool, path in items:
        start = offsets.get(path, 0)
        if os.path.getsize(path) <= start:
            continue
        if start == 0 and is_sweep_session(tool, path):
            pending[path] = os.path.getsize(path)
            continue
        pairs, end = turns(tool, path, start)
        if not pairs:
            pending[path] = end
            continue
        block = [f"### {tool} | {os.path.basename(os.path.dirname(path))} | {os.path.basename(path)[:44]}"]
        for agent, user in pairs:
            block.append(f"- agent before: {clip(agent, 700) or '(none)'}\n  user: {clip(user, 2500)}")
        chunk = "\n".join(block) + "\n"
        if parts and size + len(chunk) > MAX_CHARS:
            deferred += 1
            continue
        parts.append(chunk)
        size += len(chunk)
        pending[path] = end
    save(PENDING, pending)
    if deferred:
        print(f"<!-- {deferred} transcripts deferred to the next sweep (size cap {MAX_CHARS} chars) -->")
    print("\n".join(parts))


def cmd_commit():
    pending = load(PENDING, None)
    if pending is None:
        sys.exit("nothing pending")
    save(OFFSETS, pending)
    os.remove(PENDING)


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["init"]:
        cmd_init()
    elif args[:1] == ["build"]:
        cmd_build(args[2] if args[1:2] == ["--only"] and len(args) > 2 else None)
    elif args[:1] == ["commit"]:
        cmd_commit()
    else:
        sys.exit(__doc__)
