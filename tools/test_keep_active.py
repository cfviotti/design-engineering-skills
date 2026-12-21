#!/usr/bin/env python3
"""Checks which words in a message count as naming a skill. Run by install.sh before every build:
a false match here would switch the design skills on in sessions that never asked for them."""
import importlib.util
import pathlib
import sys

path = pathlib.Path(__file__).resolve().parent.parent / "plugin" / "hooks" / "keep_active.py"
spec = importlib.util.spec_from_file_location("keep_active", path)
keep_active = importlib.util.module_from_spec(spec)
spec.loader.exec_module(keep_active)

FOLDERS = {
    "look", "feel", "frame", "prototype", "audit", "carve", "seam-check", "grilling", "learn-taste", "learn-standards",
    "look-better-layout", "look-variant", "feel-animate", "carve-codebase-design",
}
CASES = {
    "$design-eng:prototype test a new flow": ["prototype"],
    "/design-eng:prototype from an existing product": ["prototype"],
    "The prototype is in src/prototype/index.ts": [],
    "/design-eng:look better-ui variant": ["look"],
    "pls use GOOD [$design-eng:look](/Users/x/.codex/plugins/cache/m/design-eng/local/skills/look/SKILL.md) here": ["look"],
    "remember pls /look and /feel ;)": ["look", "feel"],
    "this is /feel:animate craft levels now!": ["feel-animate"],
    "use look:better-layout and look:variant.": ["look-better-layout", "look-variant"],
    "do a /design-eng:seam-check, then /frame.": ["seam-check", "frame"],
    "$design-eng:look:variant please": ["look-variant"],
    "(/feel)": ["feel"],
    "it should look good and feel fast, frame it": [],
    "open src/look/index.ts and https://x.com/feel": [],
    "see look.md and /look/foo": [],
    "look:nonexistent": [],
    "cd $look && echo $feel": [],
}
OFF_CASES = {"design skills off": True, " /design skills off. ": True, "do not write design skills off in the copy": False}

failures = [(text, keep_active.named_skills(text, FOLDERS), want) for text, want in CASES.items()
            if keep_active.named_skills(text, FOLDERS) != want]
for text, got, want in failures:
    print(f"FAIL {text!r}: got {got}, want {want}", file=sys.stderr)
for text, want in OFF_CASES.items():
    if bool(keep_active.OFF.fullmatch(text)) != want:
        failures.append(text)
        print(f"FAIL off switch on {text!r}: want {want}", file=sys.stderr)
sys.exit(1 if failures else 0)
