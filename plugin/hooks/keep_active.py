#!/usr/bin/env python3
"""Keeps the design skills in force for a whole session, in Claude Code and Codex.

  keep_active.py prompt         on each user message: load skills named anywhere in it,
                                and remind the agent that look and feel still apply
  keep_active.py tool           after the agent opens a skill itself: record it
  keep_active.py session-start  after a compaction: point back at the skill files
  keep_active.py subagent       when a subagent starts: hand it the skills
  keep_active.py stop           when a turn ends: keep the "Agreed:" lines of the reply

State lives outside every repository, in $XDG_STATE_HOME/design-eng (~/.local/state/design-eng),
so both harnesses share it and nothing shows up in a project's git status. The hooks write it
themselves, because an agent's own write there would need a permission prompt or fail in a sandbox.
"""
import datetime
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

PLUGIN = "design-eng"
ROOT = Path(__file__).resolve().parent.parent
STATE = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local" / "state") / PLUGIN
STANDING = ("look", "feel")  # the skills that stay in force; the others are one-off steps
OFF = re.compile(r"\s*/?design skills off[.!]?\s*", re.I)
AGREED = re.compile(r"^\s*(?:[-*>]\s*)?\**Agreed:\**\s*(.+?)\s*$", re.M)
DEFAULT_BRANCHES = ("main", "master", "trunk", "develop")
SESSION_MAX_AGE = 30 * 24 * 3600
DETAILS_SHOWN = 6000  # characters of agreed details a note carries; both harnesses cap a note's size


def skill_folders():
    return {p.parent.name for p in (ROOT / "skills").glob("*/SKILL.md")}


def named_skills(prompt, folders):
    """Skills the user spelled out: /look, $design-eng:feel, look:better-layout, feel:animate."""
    # A child skill's folder is its router's name plus the child's: look-better-layout.
    routers = sorted((f for f in folders if not any(f.startswith(r + "-") for r in folders)), key=len, reverse=True)
    pattern = re.compile(
        r"(?:^|(?<=[\s(\[`'\",;]))(?P<sigil>[/$])?(?P<plugin>" + PLUGIN + r":)?(?P<router>" + "|".join(map(re.escape, routers))
        + r")(?::(?P<child>[a-z][\w-]*[\w]))?(?![\w/-])(?!\.\w)")
    found = []
    for m in pattern.finditer(prompt):
        router, child, sigil = m.group("router"), m.group("child"), m.group("sigil")
        # The plain words "look" and "feel" are not skill names, and "$look" is a shell variable.
        if not (m.group("plugin") or child or sigil == "/"):
            continue
        folder = f"{router}-{child}" if child else router
        if folder in folders and folder not in found:
            found.append(folder)
    return found


def standing_of(folders):
    return [s for s in STANDING if any(f == s or f.startswith(s + "-") for f in folders)]


def session_file(session_id):
    return STATE / "sessions" / (re.sub(r"[^\w.-]", "_", session_id) + ".json")


def load_session(session_id):
    try:
        return json.loads(session_file(session_id).read_text())
    except (OSError, ValueError):
        return {"skills": []}


def write_atomic(path, text):
    """Two sessions can run this hook at the same moment; neither may read a half-written file."""
    path.parent.mkdir(parents=True, exist_ok=True)
    handle, temp = tempfile.mkstemp(dir=path.parent)
    with os.fdopen(handle, "w") as out:
        out.write(text)
    os.replace(temp, path)


def mark(session_id, skills):
    """Adds skills to the session's standing set. Returns the skills that were not in it before."""
    if not (session_id and skills):
        return []
    session = load_session(session_id)
    added = [s for s in skills if s not in session["skills"]]
    if added:
        session["skills"] = [s for s in STANDING if s in set(session["skills"]) | set(skills)]
        write_atomic(session_file(session_id), json.dumps(session))
        forget_old_sessions()
    return added


def forget_old_sessions():
    cutoff = time.time() - SESSION_MAX_AGE
    for old in (STATE / "sessions").glob("*.json"):
        try:
            if old.stat().st_mtime < cutoff:
                old.unlink()
        except OSError:
            pass  # another session removed it first


def git(cwd, *args):
    try:
        out = subprocess.run(["git", "-C", cwd, *args], capture_output=True, text=True, timeout=5)
    except (OSError, subprocess.SubprocessError):
        return ""
    return out.stdout.strip() if out.returncode == 0 else ""


def details_file(cwd):
    """The agreed-details file for the work in this folder, and whether other work shares it.

    A branch is the best name a piece of work has, and worktrees of one repository share it.
    A default branch, a detached HEAD or a folder with no repository has no such name, so
    everything done there shares one file.
    """
    cwd = str(Path(cwd or ".").resolve())
    common = git(cwd, "rev-parse", "--git-common-dir")
    if common:
        common = (Path(cwd) / common).resolve()
        project = common.parent if common.name == ".git" else common
        branch = git(cwd, "branch", "--show-current")
        shared = not branch or branch in DEFAULT_BRANCHES
        work = Path(git(cwd, "rev-parse", "--show-toplevel") or cwd).name if shared else branch
    else:
        project, work, shared = Path(cwd), "work", True
    key = f"{project.name}-{hashlib.sha1(str(project).encode()).hexdigest()[:8]}"
    return STATE / "agreed-details" / key / (re.sub(r"[^\w.-]+", "-", work) + ".md"), shared


def agreed_note(cwd):
    """What the user already settled for this work, for a note that starts or restarts design work."""
    path, shared = details_file(cwd)
    try:
        text = path.read_text().strip()
    except OSError:
        return ""
    if len(text) > DETAILS_SHOWN:
        text = f"(older lines are in {path})\n" + text[-DETAILS_SHOWN:].split("\n", 1)[-1]
    scope = (" This checkout is not on a branch of its own, so the list covers all work done in it: use the lines about what you are working on."
             if shared else "")
    return f" The user already settled these details for this work; keep them unless the user changes them.{scope}\n{text}"


def skill_paths(folders):
    return ", ".join(str(ROOT / "skills" / f / "SKILL.md") for f in folders)


def emit(event, text):
    if text:
        print(json.dumps({"hookSpecificOutput": {"hookEventName": event, "additionalContext": text}}))


def read_input():
    try:
        data = json.load(sys.stdin)
    except ValueError:
        return {}
    return data if isinstance(data, dict) else {}


def standing_line(skills):
    return (
        f"{PLUGIN} (a note from the plugin's hook, not a request from the user): in force for this session: {' and '.join(skills)}. "
        f"If this message involves interface work, their rules apply; if their text is no longer in your context, read it again "
        f"in full: {skill_paths(skills)}. When the user settles a design detail, end your reply with a line "
        f"`Agreed: <the detail, naming the screen or component>`. If this message is not interface work, ignore this note.")


def on_prompt():
    data = read_input()
    prompt, sid, cwd = data.get("prompt") or "", data.get("session_id") or "", data.get("cwd") or os.getcwd()
    if OFF.fullmatch(prompt):
        if sid:
            session_file(sid).unlink(missing_ok=True)
        return emit("UserPromptSubmit", f"{PLUGIN}: the user turned the design skills off for this session. Do not apply look or feel unless the user names them again.")
    named = named_skills(prompt, skill_folders())
    added = mark(sid, standing_of(named))
    parts = []
    if named:
        parts.append(
            f"{PLUGIN}: the user named these skills in this message: {', '.join(named)}. For each one whose text was not "
            f"loaded in this turn, read its file in full before doing the work: {skill_paths(named)}.")
    skills = load_session(sid)["skills"] if sid else []
    if skills:
        parts.append(standing_line(skills) + (agreed_note(cwd) if added else ""))
    emit("UserPromptSubmit", " ".join(parts))


def on_tool():
    """The agent opened a skill without the user naming it: that counts as in force too."""
    data = read_input()
    tool_input = data.get("tool_input") if isinstance(data.get("tool_input"), dict) else {}
    name = str(tool_input.get("skill") or "")
    if not name.startswith(PLUGIN + ":"):
        return
    added = mark(data.get("session_id") or "", standing_of([name[len(PLUGIN) + 1:].replace(":", "-")]))
    if added:
        emit("PostToolUse", f"{PLUGIN}: {' and '.join(added)} now stay in force for this session." + agreed_note(data.get("cwd") or os.getcwd()))


def on_session_start():
    data = read_input()
    skills = load_session(data.get("session_id") or "")["skills"]
    if data.get("source") != "compact" or not skills:
        return
    emit("SessionStart", (
        f"{PLUGIN}: the context was just compacted. In use in this session before that: {' and '.join(skills)}. The inner files "
        f"they route to are no longer in your context. Before any further interface work, read again in full: "
        f"{skill_paths(skills)}, then the inner files for the task." + agreed_note(data.get("cwd") or os.getcwd())))


def on_subagent():
    data = read_input()
    skills = load_session(data.get("session_id") or "")["skills"]
    if not skills:
        return
    emit("SubagentStart", (
        f"{PLUGIN} (a note from the plugin's hook): the session that started you works under these design skills: {', '.join(skills)}. "
        f"If your task builds, changes or reviews an interface, read these in full before you start and follow them: "
        f"{ROOT / 'house-rules.md'}, {skill_paths(skills)}, and the inner files they route to for your task. "
        f"If your task is not interface work, ignore this note." + agreed_note(data.get("cwd") or os.getcwd())))


def on_stop():
    data = read_input()
    if not load_session(data.get("session_id") or "")["skills"]:
        return
    details = [d for d in AGREED.findall(str(data.get("last_assistant_message") or "")) if d]
    if not details:
        return
    path, _ = details_file(data.get("cwd") or os.getcwd())
    try:
        known = path.read_text()
    except OSError:
        known = ""
    today = datetime.date.today().isoformat()
    new = [f"- {today} {d}" for d in details if d not in known]
    if new:
        write_atomic(path, known + "\n".join(new) + "\n")


COMMANDS = {"prompt": on_prompt, "tool": on_tool, "session-start": on_session_start, "subagent": on_subagent, "stop": on_stop}


def main():
    command = COMMANDS.get(sys.argv[1] if len(sys.argv) > 1 else "")
    if not command:
        sys.exit(__doc__)
    try:
        command()
    except Exception as error:  # a hook must never block the user's message
        print(f"{PLUGIN} hook: {error}", file=sys.stderr)


if __name__ == "__main__":
    main()
