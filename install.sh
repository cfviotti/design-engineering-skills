#!/usr/bin/env bash
# Builds dist/ (vendor copies + house-rule patches + the routers and frame) and links
# them into Claude Code and Codex.
#   ./install.sh            rebuild with the current mode (auto by default)
#   ./install.sh --auto     agents may pick look/feel/audit/frame on their own
#   ./install.sh --manual   they run only when called by name (/look, $look)
#   ./install.sh --check    build into a temp folder only; proves the patches apply
#   ./install.sh --uninstall  remove the links and the learn hooks (the repo stays)
# look/feel/audit/frame follow the mode; learn-taste and learn-standards are always manual-only.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
ROUTERS=(look feel audit frame)
LEARN=(learn-taste learn-standards)
ALL=("${ROUTERS[@]}" "${LEARN[@]}")
SETTINGS="$HOME/.claude/settings.json"
TARGETS=("$HOME/.claude/skills" "$HOME/.agents/skills")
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

unlink_all() {
  hooks remove && echo "removed learn hooks from $SETTINGS"
  for t in "${TARGETS[@]}"; do
    for r in "${ALL[@]}"; do
      if [ -L "$t/$r" ] && [[ "$(readlink "$t/$r")" == "$ROOT/dist/"* ]]; then
        rm "$t/$r" && echo "unlinked $t/$r"
      fi
    done
  done
}

check_only=0
case "${1:-}" in
  --auto) echo auto > "$MODE_FILE" ;;
  --manual) echo manual > "$MODE_FILE" ;;
  --check) check_only=1 ;;
  --uninstall) unlink_all; exit 0 ;;
  "") ;;
  *) die "unknown option $1 (use --auto, --manual, --check or --uninstall)" ;;
esac
MODE="$(cat "$MODE_FILE" 2>/dev/null || echo auto)"
[ "$MODE" = auto ] || [ "$MODE" = manual ] || die "bad mode in .mode: $MODE"

BUILD="$ROOT/.dist.tmp"
rm -rf "$BUILD"
mkdir -p "$BUILD"
cp -R "$ROOT/vendor" "$BUILD/vendor"
[ -d "$ROOT/house" ] && cp -R "$ROOT/house" "$BUILD/house"

# Patches fail loudly: one that no longer applies stops the build and nothing changes.
cd "$ROOT"
for p in "$ROOT"/patches/*.patch; do
  git apply --check -p1 --directory=.dist.tmp/vendor "$p" 2>/dev/null \
    || { rm -rf "$BUILD"; die "patch no longer applies: $(basename "$p"). Upstream changed; regenerate it."; }
  git apply -p1 --directory=.dist.tmp/vendor "$p"
done

python3 - "$ROOT" "$BUILD" "$MODE" "${ALL[@]}" <<'PY'
import os, sys, pathlib
root, build, mode, *routers = sys.argv[1:]
final_vendor = f"{root}/dist/vendor"
final_house = f"{root}/dist/house"
rules = pathlib.Path(f"{root}/routers/house-rules.md").read_text().rstrip() + "\n"
ux_file = pathlib.Path(f"{root}/routers/ux-rows.md")
ux_rows = ux_file.read_text().rstrip() + "\n" if ux_file.exists() else ""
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
    "learn-taste": {"{{LENS}}": "design", "{{PROFILE}}": "{{REPO}}/profiles/design-profile.md", "{{SKILL}}": "learn-taste"},
    "learn-standards": {"{{LENS}}": "engineering", "{{PROFILE}}": "{{REPO}}/profiles/engineering-profile.md", "{{SKILL}}": "learn-standards"},
}
for hs in pathlib.Path(f"{build}/house").glob("*/SKILL.md"):
    t = hs.read_text().replace("{{V}}", final_vendor)
    if "{{" in t:
        sys.exit(f"unfilled marker in {hs}")
    hs.write_text(t)
for r in routers:
    s = pathlib.Path(f"{root}/routers/{r}.md").read_text()
    s = s.replace("{{CLAUDE_INVOCATION}}", "disable-model-invocation: true\n" if mode == "manual" else "")
    if r in learn_vars:
        s = s.replace("{{LEARN_METHOD}}", method)
        for k, v in learn_vars[r].items():
            s = s.replace(k, v)
        s = s.replace("{{REPO}}", root)
    s = s.replace("{{HOUSE_RULES}}", rules).replace("{{UX_ROWS}}", ux_rows).replace("{{V}}", final_vendor).replace("{{H}}", final_house)
    if "{{" in s:
        sys.exit(f"unfilled marker in {r}")
    for ch in "\u2014\u2013":
        if ch in s:
            sys.exit(f"dash character in router {r}")
    d = pathlib.Path(f"{build}/{r}/agents")
    d.mkdir(parents=True)
    (d.parent / "SKILL.md").write_text(s)
    name, short = blurbs[r]
    (d / "openai.yaml").write_text(
        f'interface:\n  display_name: "{name}"\n  short_description: "{short}"\n'
        f"policy:\n  allow_implicit_invocation: {'false' if mode == 'manual' or r in learn_vars else 'true'}\n")
PY

if [ "$check_only" = 1 ]; then
  rm -rf "$BUILD"
  echo "check passed: every patch applies and the routers render"
  exit 0
fi

rm -rf "$ROOT/dist"
mv "$BUILD" "$ROOT/dist"

for t in "${TARGETS[@]}"; do
  mkdir -p "$t"
  for r in "${ALL[@]}"; do
    if [ -e "$t/$r" ] && ! { [ -L "$t/$r" ] && [[ "$(readlink "$t/$r")" == "$ROOT/dist/"* ]]; }; then
      die "$t/$r exists and is not ours; move it away first"
    fi
    ln -sfn "$ROOT/dist/$r" "$t/$r"
  done
done
[ -f "$ROOT/.learn-state/offsets.json" ] || python3 "$ROOT/tools/digest.py" init
hooks add
echo "installed look, feel, audit, frame ($MODE mode) and learn-taste, learn-standards (manual) for Claude Code and Codex; learn hooks in $SETTINGS"
