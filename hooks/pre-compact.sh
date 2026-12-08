#!/usr/bin/env bash
# PreCompact: sweep this session's transcript before its early turns are summarized.
[ -n "${LEARN_SWEEP:-}" ] && exit 0
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
tp="$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("transcript_path",""))' 2>/dev/null)"
[ -n "$tp" ] && [ -f "$tp" ] || exit 0
nohup "$ROOT/tools/sweep.sh" --only "$tp" >/dev/null 2>&1 &
disown 2>/dev/null || true
exit 0
