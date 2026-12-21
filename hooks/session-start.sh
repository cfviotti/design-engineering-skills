#!/usr/bin/env bash
# SessionStart: tell the agent to log corrections as candidates, nudge a review
# at 24 ready, and start a background sweep (at most every 20 minutes).
[ -n "${LEARN_SWEEP:-}" ] && exit 0
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STATE="$ROOT/.learn-state"
mkdir -p "$STATE"
ctx="Learning loop: when the user corrects a design (UI or UX) or engineering choice in this session (an explicit correction, an edit to a file you wrote, repeated nudges, a rejection, or a confirmed non-obvious choice), find the root concern behind it (the ladder in $ROOT/learn/METHOD.md) and add it as an instance to the candidate with that root, or write a new one, following $ROOT/learn/FORMAT.md, without including it in the requested deliverable. Never record secrets or private project details. Candidates are never rules: do not apply them. Only $ROOT/profiles/ holds approved rules."
# throttle the sweep
stamp="$STATE/last-sweep"
if [ -z "$(find "$stamp" -mmin -20 2>/dev/null)" ]; then
  touch "$stamp"
  nohup "$ROOT/tools/sweep.sh" >/dev/null 2>&1 &
  disown 2>/dev/null || true
fi

python3 "$ROOT/hooks/review.py" "$ctx"
