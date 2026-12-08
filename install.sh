#!/usr/bin/env bash
# Builds dist/ (vendor copies + house-rule patches + the three routers) and links
# the routers into Claude Code and Codex.
#   ./install.sh            rebuild with the current mode (auto by default)
#   ./install.sh --auto     agents may pick look/feel/audit on their own
#   ./install.sh --manual   they run only when called by name (/look, $look)
#   ./install.sh --check    build into a temp folder only; proves the patches apply
#   ./install.sh --uninstall  remove the links (the repo stays)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
ROUTERS=(look feel audit)
TARGETS=("$HOME/.claude/skills" "$HOME/.agents/skills")
MODE_FILE="$ROOT/.mode"

die() { echo "install: $*" >&2; exit 1; }

unlink_all() {
  for t in "${TARGETS[@]}"; do
    for r in "${ROUTERS[@]}"; do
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

python3 - "$ROOT" "$BUILD" "$MODE" "${ROUTERS[@]}" <<'PY'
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
}
for hs in pathlib.Path(f"{build}/house").glob("*/SKILL.md"):
    t = hs.read_text().replace("{{V}}", final_vendor)
    if "{{" in t:
        sys.exit(f"unfilled marker in {hs}")
    hs.write_text(t)
for r in routers:
    s = pathlib.Path(f"{root}/routers/{r}.md").read_text()
    s = s.replace("{{CLAUDE_INVOCATION}}", "disable-model-invocation: true\n" if mode == "manual" else "")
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
        f"policy:\n  allow_implicit_invocation: {'false' if mode == 'manual' else 'true'}\n")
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
  for r in "${ROUTERS[@]}"; do
    if [ -e "$t/$r" ] && ! { [ -L "$t/$r" ] && [[ "$(readlink "$t/$r")" == "$ROOT/dist/"* ]]; }; then
      die "$t/$r exists and is not ours; move it away first"
    fi
    ln -sfn "$ROOT/dist/$r" "$t/$r"
  done
done
echo "installed look, feel, audit in $MODE mode for Claude Code and Codex (new sessions pick it up)"
