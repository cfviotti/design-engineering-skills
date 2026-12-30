#!/usr/bin/env bash
# Builds dist/ as the design-eng plugin (vendor copies + house-rule patches, the
# routers, grilling, the learn skills, and each vendor skill on its own) and installs
# it in Claude Code and Codex through the local marketplace in .claude-plugin/.
#   ./install.sh            rebuild with the current mode (auto by default)
#   ./install.sh --with-comms  also install the adjacent communication-skills checkout
#   ./install.sh --learning     enable Claude transcript review across both clients
#   ./install.sh --no-learning  remove the transcript review hooks
#   ./install.sh --auto     agents may pick look/feel/audit/frame/prototype/carve/seam-check/grilling on their own
#   ./install.sh --manual   they run only when called by name (/design-eng:look, $design-eng:look)
#   ./install.sh --check    build into a temp folder only; proves the patches apply
#   ./install.sh --uninstall  remove the plugin, the marketplace and the learn hooks (the repo stays)
# look/feel/audit/frame/prototype/carve/seam-check and grilling follow the mode. learn-taste, learn-standards and every
# vendor skill (design-eng:look:better-layout, design-eng:carve:codebase-design) are always manual-only.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PLUGIN=design-eng
MARKET=design-engineering-skills
ROUTERS=(look feel audit frame prototype carve seam-check)
LEARN=(learn-taste learn-standards)
ALL=("${ROUTERS[@]}" "${LEARN[@]}")
SETTINGS="$HOME/.claude/settings.json"
OLD_LINK_DIRS=("$HOME/.claude/skills" "$HOME/.agents/skills")
CODEX="${CODEX:-$(command -v codex || echo /Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex)}"
MODE_FILE="$ROOT/.mode"

die() { echo "install: $*" >&2; exit 1; }

hooks() {  # hooks add|remove: manage the learn hooks in Claude Code's settings.json
  python3 - "$1" "$ROOT" "$SETTINGS" <<'PY2'
import json, sys, os, shlex, tempfile
action, root, path = sys.argv[1:]
s = json.load(open(path)) if os.path.exists(path) else {}
before = json.dumps(s)
hooks = s.setdefault("hooks", {})
mine = f"{root}/hooks/"
for event in ("SessionStart", "PreCompact"):
    script = "session-start.sh" if event == "SessionStart" else "pre-compact.sh"
    command = shlex.quote(mine + script)
    groups = []
    for group in hooks.get(event, []):
        handlers = group.get("hooks", [])
        kept = [h for h in handlers if h.get("command") not in (command, mine + script)]
        if len(kept) == len(handlers):
            groups.append(group)
        elif kept:
            groups.append({**group, "hooks": kept})
    if action == "add":
        groups.append({"hooks": [{"type": "command", "command": command, "timeout": 15}]})
    if groups:
        hooks[event] = groups
    else:
        hooks.pop(event, None)
if not hooks:
    s.pop("hooks")
if json.dumps(s) != before:
    directory = os.path.dirname(path)
    os.makedirs(directory, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", dir=directory, delete=False) as out:
        json.dump(s, out, indent=2)
        out.write("\n")
    os.replace(out.name, path)
PY2
}

remove_old_links() {  # the pre-plugin install linked each skill straight into the skills folders
  for t in "${OLD_LINK_DIRS[@]}"; do
    for r in "${ALL[@]}"; do
      if [ -L "$t/$r" ] && [[ "$(readlink "$t/$r")" == "$ROOT/dist/"* ]]; then
        rm "$t/$r" && echo "unlinked old $t/$r"
      fi
    done
  done
}

uninstall_all() {
  hooks remove && echo "removed learn hooks from $SETTINGS"
  remove_old_links
  claude plugin uninstall "$PLUGIN@$MARKET" >/dev/null 2>&1 && echo "removed $PLUGIN from Claude Code" || true
  claude plugin marketplace remove "$MARKET" >/dev/null 2>&1 || true
  if [ -x "$CODEX" ]; then
    "$CODEX" plugin remove "$PLUGIN@$MARKET" >/dev/null 2>&1 && echo "removed $PLUGIN from Codex" || true
    "$CODEX" plugin marketplace remove "$MARKET" >/dev/null 2>&1 || true
  fi
  local state="${XDG_STATE_HOME:-$HOME/.local/state}/$PLUGIN"
  rm -rf "$state/sessions"
  [ -d "$state/agreed-details" ] && echo "kept your agreed-details notes in $state/agreed-details; delete that folder to remove them" || true
}

[ "$#" -le 1 ] || die "run one option at a time"
check_only=0
learning=keep
with_comms=0
case "${1:-}" in
  --learning) learning=on ;;
  --no-learning) hooks remove; echo "Transcript review hooks removed."; exit 0 ;;
  --with-comms) with_comms=1 ;;
  --auto) echo auto > "$MODE_FILE" ;;
  --manual) echo manual > "$MODE_FILE" ;;
  --check) check_only=1 ;;
  --uninstall) uninstall_all; exit 0 ;;
  "") ;;
  *) die "unknown option $1 (see install.sh for options)" ;;
esac
if [ "$check_only" != 1 ]; then
  if ! command -v claude >/dev/null; then
    [ "$learning" != on ] || die "--learning requires Claude Code"
    [ -x "$CODEX" ] || die "install Claude Code or set CODEX to the Codex executable"
  fi
  if [ "$with_comms" = 1 ]; then
    COMMS="$(dirname "$ROOT")/communication-skills"
    [ -f "$COMMS/plugin/.claude-plugin/plugin.json" ] || die "clone communication-skills beside this repository first"
  fi
fi
MODE="$(cat "$MODE_FILE" 2>/dev/null || echo auto)"
[ "$MODE" = auto ] || [ "$MODE" = manual ] || die "bad mode in .mode: $MODE"

python3 -B "$ROOT/tools/test_keep_active.py" || die "keep_active.py no longer recognises skill names correctly; see the failures above"

BUILD="$ROOT/.dist.tmp"
rm -rf "$BUILD"
mkdir -p "$BUILD"
cp -R "$ROOT/vendor" "$BUILD/vendor"
cp "$ROOT/LICENSE" "$BUILD/LICENSE"

# Patches fail loudly: one that no longer applies stops the build and nothing changes.
cd "$ROOT"
for p in "$ROOT"/patches/*.patch; do
  git apply --check -p1 --directory=.dist.tmp/vendor "$p" 2>/dev/null \
    || { rm -rf "$BUILD"; die "patch no longer applies: $(basename "$p"). Upstream changed; regenerate it."; }
  git apply -p1 --directory=.dist.tmp/vendor "$p"
done

python3 - "$ROOT" "$BUILD" "$MODE" "$PLUGIN" "${ALL[@]}" <<'PY'
import hashlib, json, shutil, sys, pathlib
root, build, mode, plugin, *routers = sys.argv[1:]
final = f"{root}/dist"
final_vendor = f"{final}/vendor"
build_p = pathlib.Path(build)

# Only the path enters the plugin. Edits to private rules need no rebuild.
preferences = pathlib.Path(root) / "preferences"
local_path = preferences / "overrides.local.md"
if not local_path.is_file():
    # Existing installations can move their private file on their own schedule.
    local_path = pathlib.Path(root) / "house-rules.local.md"
local_note = ""
if local_path.is_file():
    local_note = (
        f"Before applying these defaults, read `{local_path}` if available. "
        "Use only rules that match the current project. Project instructions come first, "
        "then local preferences, then plugin defaults.\n\n"
    )

# Keep the installed entry points stable for shortcuts, hooks and prototypes.
design = (preferences / "design.md").read_text()
stack = (preferences / "stack.md").read_text().strip()
rules = (design.replace("{{STACK}}", stack)
               .replace("{{ROOT}}", final)
               .replace("{{PLUGIN}}", plugin))
(build_p / "house-rules.md").write_text(local_note + rules)
# carve is about code, so it inlines its own rules; the design rules cover UI.
seams = (preferences / "seams.md").read_text().strip()
code_rules = ((preferences / "engineering.md").read_text().rstrip()
              .replace("{{SEAMS}}", seams).replace("{{PLUGIN}}", plugin) + "\n")
(build_p / "house-rules-code.md").write_text(local_note + code_rules)
rules_for = {"carve": ("house-rules-code.md", code_rules)}
blurbs = {
    "look": ("Look", "Layout, type, color, copy, UX and design reviews (Krehel)"),
    "feel": ("Feel", "Motion and interaction feel (Emil Kowalski)"),
    "audit": ("Audit", "Web Interface Guidelines checklist (Vercel)"),
    "frame": ("Frame", "Problem framing before design: who, job, evidence, signal"),
    "prototype": ("Prototype", "Build, test and hand off an interactive product prototype"),
    "carve": ("Carve", "Design interfaces and decide which side owns each behavior (Matt Pocock)"),
    "seam-check": ("Seam Check", "Check ownership and caller behavior across a change, including work in progress"),
    "learn-taste": ("Learn Taste", "Review captured design taste into the design profile"),
    "learn-standards": ("Learn Standards", "Review captured engineering standards into the engineering profile"),
}
method = pathlib.Path(f"{root}/learn/METHOD.md").read_text().rstrip() + "\n"
learn_vars = {
    "learn-taste": {"{{LENS}}": "design", "{{PROFILE}}": "{{REPO}}/profiles/design-profile.md", "{{SKILL}}": f"{plugin}:learn-taste"},
    "learn-standards": {"{{LENS}}": "engineering", "{{PROFILE}}": "{{REPO}}/profiles/engineering-profile.md", "{{SKILL}}": f"{plugin}:learn-standards"},
}

def krehel_index():
    """The rule names of each Krehel domain skill, read from the patched copies so the index follows upstream."""
    lines = []
    for skill in ("better-layout", "better-typography", "better-colors", "better-ui", "better-writing"):
        text = (build_p / "vendor" / "krehel" / skill / "SKILL.md").read_text()
        names = [l[3:].strip() for l in text.splitlines() if l.startswith("## ") and l[3:].strip() not in ("Before you finish", "Reporting")]
        if not names:
            sys.exit(f"no rule headings found in krehel/{skill}")
        lines.append(f"- `{skill}`: " + ". ".join(names) + ".")
    return "\n".join(lines)

def no_dashes(text, where):
    for ch in "—–":
        if ch in text:
            sys.exit(f"dash character in {where}")

def codex_yaml(folder, name, short, implicit):
    d = folder / "agents"
    d.mkdir(parents=True, exist_ok=True)
    (d / "openai.yaml").write_text(
        f'interface:\n  display_name: "{name}"\n  short_description: "{short}"\n'
        f"policy:\n  allow_implicit_invocation: {'true' if implicit else 'false'}\n")

skills = build_p / "skills"
for r in routers:
    source = pathlib.Path(root) / "skills" / r
    s = (source / "SKILL.md").read_text()
    s = s.replace("{{CLAUDE_INVOCATION}}", "disable-model-invocation: true\n" if mode == "manual" else "")
    if r in learn_vars:
        s = s.replace("{{LEARN_METHOD}}", method)
        for k, v in learn_vars[r].items():
            s = s.replace(k, v)
        s = s.replace("{{REPO}}", root)
    s = s.replace("{{HOUSE_RULES}}", rules_for.get(r, ("", rules))[1]).replace("{{V}}", final_vendor).replace("{{PLUGIN}}", plugin)
    s = s.replace("{{SEAMS}}", seams).replace("{{ROOT}}", final).replace("{{KREHEL_INDEX}}", krehel_index())
    if "{{" in s:
        sys.exit(f"unfilled marker in {r}")
    no_dashes(s, f"router {r}")
    if local_note and r not in learn_vars:
        header, body = s.split("\n---\n", 1)
        s = header + "\n---\n\n" + local_note + body.lstrip()
    d = skills / r
    d.mkdir(parents=True)
    (d / "SKILL.md").write_text(s)
    for folder, pattern in (("references", "*.md"), ("scripts", "*.py"), ("assets", "*.cjs")):
        for resource in sorted((source / folder).glob(pattern)):
            no_dashes(resource.read_text(), resource.name)
            (d / folder).mkdir(exist_ok=True)
            shutil.copy2(resource, d / folder / resource.name)
    name, short = blurbs[r]
    codex_yaml(d, name, short, mode == "auto" and r not in learn_vars)

# Each vendor skill also installs on its own, manual-only, under its router's name:
# design-eng:look:better-layout. Skipped: what the house rules route elsewhere or replace
# (Krehel's better-motion, Emil's break-ui and prototype) and Emil's learn-taste (ours replaces it).
children = {
    "look": ("krehel", {"better-motion"}),
    "feel": ("emil", {"break-ui", "prototype", "learn-taste"}),
    "carve": ("pocock", {"grilling"}),
}
for parent, (author, skip) in children.items():
    for src in sorted((build_p / "vendor" / author).glob("*/SKILL.md")):
        child = src.parent.name
        if child in skip:
            continue
        dest = skills / f"{parent}-{child}"
        shutil.copytree(src.parent, dest)
        text = (dest / "SKILL.md").read_text()
        if not text.startswith("---\n"):
            sys.exit(f"no front matter in {src}")
        head, body = text[4:].split("\n---\n", 1)
        lines = [l for l in head.splitlines() if not l.startswith(("name:", "disable-model-invocation:"))]
        desc = next((l[len("description:"):].strip() for l in lines if l.startswith("description:")), "")
        head = "\n".join([f"name: {parent}:{child}", *lines, "disable-model-invocation: true"])
        preamble = (
            f"> Part of `{plugin}`, under its house rules: read `{final}/{rules_for.get(parent, ('house-rules.md',))[0]}` first; where it differs from this file, the house rules win. "
            f"Skills this file names by name, or says to call with the Skill tool, live at `{final_vendor}/{author}/<name>/SKILL.md`: read them there.\n\n")
        (dest / "SKILL.md").write_text(f"---\n{head}\n---\n\n{preamble}{body.lstrip()}")
        shutil.rmtree(dest / "agents", ignore_errors=True)
        short = desc.split(". ")[0][:90].replace('"', "'")
        codex_yaml(dest, f"{parent.title()}: {child}", short, False)

# grilling is not about code or design alone, so it installs at the top level and follows the mode.
src = build_p / "vendor" / "pocock" / "grilling"
dest = skills / "grilling"
shutil.copytree(src, dest)
text = (dest / "SKILL.md").read_text()
head, body = text[4:].split("\n---\n", 1)
if mode == "manual":
    head += "\ndisable-model-invocation: true"
no_dashes(text, "grilling")
(dest / "SKILL.md").write_text(f"---\n{head}\n---\n{body}")
shutil.rmtree(dest / "agents", ignore_errors=True)
codex_yaml(dest, "Grilling", "A relentless interview about a plan, decision or idea (Matt Pocock)", mode == "auto")

# plugin/ ships as it is: the hooks that keep look and feel in force, and the design critic agent.
shutil.copytree(
    f"{root}/plugin", build_p, dirs_exist_ok=True,
    ignore=shutil.ignore_patterns("__pycache__", "*.pyc", ".DS_Store"),
)
no_dashes((build_p / "agents" / "design-critic.md").read_text(), "design critic")

# Claude caches local plugins by version, including a switch between manual and auto.
fingerprint = hashlib.sha256()
for path in sorted(build_p.rglob("*")):
    if path.is_file():
        fingerprint.update(path.relative_to(build_p).as_posix().encode() + b"\0")
        fingerprint.update(hashlib.sha256(path.read_bytes()).digest())

manifest = build_p / ".claude-plugin"
manifest.mkdir()
(manifest / "plugin.json").write_text(json.dumps({
    "name": plugin,
    "version": f"0.1.0-{mode}.g{fingerprint.hexdigest()[:12]}",
    "description": "Design engineering skills: prototype, look, feel, audit and frame under one set of house rules, carve for code structure under its own, seam-check, grilling, each vendor skill on its own, and the learn-taste and learn-standards review loop.",
    "author": {"name": "Caio Viotti"},
}, indent=2) + "\n")
PY

if [ "$check_only" = 1 ]; then
  rm -rf "$BUILD"
  echo "check passed: every patch applies and the skills render"
  exit 0
fi

rm -rf "$ROOT/dist"
mv "$BUILD" "$ROOT/dist"
remove_old_links

mkdir -p "$ROOT/profiles" "$ROOT/learn/inbox" "$ROOT/learn/archive"
for lens in design engineering; do
  profile="$ROOT/profiles/$lens-profile.md"
  if [ ! -e "$profile" ]; then
    printf '# Approved %s preferences\n' "$lens" > "$profile"
  fi
done

install_plugin() {
  local repo="$1" market="$2" plugin="$3"
  if command -v claude >/dev/null; then
    claude plugin validate "$repo" >/dev/null || die "claude plugin validate failed for $repo"
    claude plugin marketplace list 2>/dev/null | grep -Fq "$market" || claude plugin marketplace add "$repo" >/dev/null
    if claude plugin list 2>/dev/null | grep -Fq "$plugin@$market"; then
      claude plugin update "$plugin@$market" >/dev/null
    else
      claude plugin install "$plugin@$market" >/dev/null
    fi
    echo "Claude Code: $plugin@$market"
  fi
  if [ -x "$CODEX" ]; then
    "$CODEX" plugin marketplace list 2>/dev/null | grep -Fq "$market" || "$CODEX" plugin marketplace add "$repo" >/dev/null
    "$CODEX" plugin add "$plugin@$market" >/dev/null
    echo "Codex: $plugin@$market"
  fi
}

install_plugin "$ROOT" "$MARKET" "$PLUGIN"
if [ "$with_comms" = 1 ]; then
  install_plugin "$COMMS" communication-skills comms
fi
if [ "$learning" = on ]; then
  if [ ! -f "$ROOT/.learn-state/offsets.json" ] || ! grep -Fq "$ROOT/hooks/session-start.sh" "$SETTINGS" 2>/dev/null; then
    (umask 077; python3 "$ROOT/tools/digest.py" init)
  fi
  hooks add
  echo "Enabled learning in $SETTINGS. New Claude Code and Codex transcript excerpts go to Claude for review."
fi
if [ -x "$CODEX" ]; then
  echo "Review plugin hooks in Codex settings before trusting them."
fi
echo "Installed $PLUGIN ($MODE mode)."
