#!/usr/bin/env bash
# Builds dist/ as the design-eng plugin (vendor copies + house-rule patches, the
# routers, frame, the learn skills, and each vendor skill on its own) and installs
# it in Claude Code and Codex through the local marketplace in .claude-plugin/.
#   ./install.sh            rebuild with the current mode (auto by default)
#   ./install.sh --auto     agents may pick look/feel/audit/frame on their own
#   ./install.sh --manual   they run only when called by name (/design-eng:look, $design-eng:look)
#   ./install.sh --check    build into a temp folder only; proves the patches apply
#   ./install.sh --uninstall  remove the plugin, the marketplace and the learn hooks (the repo stays)
# look/feel/audit/frame follow the mode. learn-taste, learn-standards and every
# vendor skill (design-eng:look:better-layout, design-eng:feel:animate) are always manual-only.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PLUGIN=design-eng
MARKET=design-engineering-skills
ROUTERS=(look feel audit frame)
LEARN=(learn-taste learn-standards)
ALL=("${ROUTERS[@]}" "${LEARN[@]}")
SETTINGS="$HOME/.claude/settings.json"
OLD_LINK_DIRS=("$HOME/.claude/skills" "$HOME/.agents/skills")
CODEX="${CODEX:-$(command -v codex || echo /Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex)}"
MODE_FILE="$ROOT/.mode"

die() { echo "install: $*" >&2; exit 1; }

hooks() {  # hooks add|remove: manage the learn hooks in Claude Code's settings.json
  python3 - "$1" "$ROOT" "$SETTINGS" <<'PY2'
import json, sys, os
action, root, path = sys.argv[1:]
s = json.load(open(path)) if os.path.exists(path) else {}
hooks = s.setdefault("hooks", {})
mine = f"{root}/hooks/"
for event in ("SessionStart", "PreCompact"):
    groups = [g for g in hooks.get(event, []) if not any(mine in h.get("command", "") for h in g.get("hooks", []))]
    if action == "add":
        script = "session-start.sh" if event == "SessionStart" else "pre-compact.sh"
        groups.append({"hooks": [{"type": "command", "command": f"{mine}{script}", "timeout": 15}]})
    if groups:
        hooks[event] = groups
    else:
        hooks.pop(event, None)
if not hooks:
    s.pop("hooks")
tmp = path + ".tmp"
json.dump(s, open(tmp, "w"), indent=2)
open(tmp, "a").write("\n")
os.replace(tmp, path)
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
}

check_only=0
case "${1:-}" in
  --auto) echo auto > "$MODE_FILE" ;;
  --manual) echo manual > "$MODE_FILE" ;;
  --check) check_only=1 ;;
  --uninstall) uninstall_all; exit 0 ;;
  "") ;;
  *) die "unknown option $1 (use --auto, --manual, --check or --uninstall)" ;;
esac
MODE="$(cat "$MODE_FILE" 2>/dev/null || echo auto)"
[ "$MODE" = auto ] || [ "$MODE" = manual ] || die "bad mode in .mode: $MODE"

BUILD="$ROOT/.dist.tmp"
rm -rf "$BUILD"
mkdir -p "$BUILD"
cp -R "$ROOT/vendor" "$BUILD/vendor"

# Patches fail loudly: one that no longer applies stops the build and nothing changes.
cd "$ROOT"
for p in "$ROOT"/patches/*.patch; do
  git apply --check -p1 --directory=.dist.tmp/vendor "$p" 2>/dev/null \
    || { rm -rf "$BUILD"; die "patch no longer applies: $(basename "$p"). Upstream changed; regenerate it."; }
  git apply -p1 --directory=.dist.tmp/vendor "$p"
done

python3 - "$ROOT" "$BUILD" "$MODE" "$PLUGIN" "${ALL[@]}" <<'PY'
import json, shutil, sys, pathlib
root, build, mode, plugin, *routers = sys.argv[1:]
final = f"{root}/dist"
final_vendor = f"{final}/vendor"
build_p = pathlib.Path(build)
rules = pathlib.Path(f"{root}/routers/house-rules.md").read_text().rstrip() + "\n"
(build_p / "house-rules.md").write_text(rules)
blurbs = {
    "look": ("Look", "Layout, type, color, copy, UX and design reviews (Krehel)"),
    "feel": ("Feel", "Motion and interaction feel (Emil Kowalski)"),
    "audit": ("Audit", "Web Interface Guidelines checklist (Vercel)"),
    "frame": ("Frame", "Problem framing before design: who, job, evidence, signal"),
    "learn-taste": ("Learn Taste", "Review captured design taste into the design profile"),
    "learn-standards": ("Learn Standards", "Review captured engineering standards into the engineering profile"),
}
method = pathlib.Path(f"{root}/learn/METHOD.md").read_text().rstrip() + "\n"
learn_vars = {
    "learn-taste": {"{{LENS}}": "design", "{{PROFILE}}": "{{REPO}}/profiles/design-profile.md", "{{SKILL}}": f"{plugin}:learn-taste"},
    "learn-standards": {"{{LENS}}": "engineering", "{{PROFILE}}": "{{REPO}}/profiles/engineering-profile.md", "{{SKILL}}": f"{plugin}:learn-standards"},
}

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
    s = pathlib.Path(f"{root}/routers/{r}.md").read_text()
    s = s.replace("{{CLAUDE_INVOCATION}}", "disable-model-invocation: true\n" if mode == "manual" else "")
    if r in learn_vars:
        s = s.replace("{{LEARN_METHOD}}", method)
        for k, v in learn_vars[r].items():
            s = s.replace(k, v)
        s = s.replace("{{REPO}}", root)
    s = s.replace("{{HOUSE_RULES}}", rules).replace("{{V}}", final_vendor).replace("{{PLUGIN}}", plugin)
    if "{{" in s:
        sys.exit(f"unfilled marker in {r}")
    no_dashes(s, f"router {r}")
    d = skills / r
    d.mkdir(parents=True)
    (d / "SKILL.md").write_text(s)
    name, short = blurbs[r]
    codex_yaml(d, name, short, mode == "auto" and r not in learn_vars)

# Each vendor skill also installs on its own, manual-only, under its router's name:
# design-eng:look:better-layout. Skipped: what the house rules route elsewhere or replace
# (Krehel's better-motion, Emil's break-ui and prototype) and Emil's learn-taste (ours replaces it).
children = {
    "look": ("krehel", {"better-motion"}),
    "feel": ("emil", {"break-ui", "prototype", "learn-taste"}),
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
            f"> Part of `{plugin}`, under its house rules: read `{final}/house-rules.md` first; where it differs from this file, the house rules win. "
            f"Skills this file names by name live at `{final_vendor}/{author}/<name>/SKILL.md`.\n\n")
        (dest / "SKILL.md").write_text(f"---\n{head}\n---\n\n{preamble}{body.lstrip()}")
        shutil.rmtree(dest / "agents", ignore_errors=True)
        short = desc.split(". ")[0][:90].replace('"', "'")
        codex_yaml(dest, f"{parent.title()}: {child}", short, False)

manifest = build_p / ".claude-plugin"
manifest.mkdir()
(manifest / "plugin.json").write_text(json.dumps({
    "name": plugin,
    "description": "Caio's design-engineering skills: look, feel, audit and frame under one set of house rules, each vendor skill on its own, and the learn-taste and learn-standards review loop.",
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

# Claude Code loads a relative-source plugin from a local marketplace in place, so a
# rebuild shows up at the next session (or /reload-plugins). Codex copies it into its
# cache, so it is re-added on every install to refresh that copy.
claude plugin validate "$ROOT" >/dev/null || die "claude plugin validate failed; run: claude plugin validate $ROOT"
claude plugin marketplace list 2>/dev/null | grep -q "$MARKET" || claude plugin marketplace add "$ROOT" >/dev/null
claude plugin list 2>/dev/null | grep -q "$PLUGIN@$MARKET" || claude plugin install "$PLUGIN@$MARKET" >/dev/null
if [ -x "$CODEX" ]; then
  "$CODEX" plugin marketplace list 2>/dev/null | grep -q "$MARKET" || "$CODEX" plugin marketplace add "$ROOT" >/dev/null
  "$CODEX" plugin add "$PLUGIN@$MARKET" >/dev/null
else
  echo "install: codex not found; Claude Code only" >&2
fi

[ -f "$ROOT/.learn-state/offsets.json" ] || python3 "$ROOT/tools/digest.py" init
hooks add
echo "installed $PLUGIN ($MODE mode) for Claude Code and Codex: $PLUGIN:look, :feel, :audit, :frame, :learn-taste, :learn-standards, and each vendor skill as $PLUGIN:look:<name> or $PLUGIN:feel:<name>; learn hooks in $SETTINGS"
