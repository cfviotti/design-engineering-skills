#!/usr/bin/env bash
# SessionStart: tell the agent to log corrections as candidates, nudge a review
# at 24 waiting, and start a background sweep (at most every 20 minutes).
[ -n "${LEARN_SWEEP:-}" ] && exit 0
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STATE="$ROOT/.learn-state"
mkdir -p "$STATE"
THRESHOLD=24

count() { /usr/bin/grep -l "^lens: $1" "$ROOT"/learn/inbox/*.md 2>/dev/null | wc -l | tr -d ' '; }
design=$(count design); eng=$(count engineering); total=$((design + eng))

ctx="Learning loop: when Caio corrects a design (UI or UX) or engineering choice in this session (an explicit correction, an edit to a file you wrote, repeated nudges, a rejection, or a confirmed non-obvious choice), add or update a candidate in $ROOT/learn/inbox/ following $ROOT/learn/FORMAT.md, without mentioning it unless he asks. Candidates are never rules: do not apply them. Only $ROOT/profiles/ holds approved rules."
if [ "$total" -ge "$THRESHOLD" ]; then
  ctx="$ctx REVIEW DUE: $total candidates are waiting ($design design, $eng engineering). In your first reply, before anything else, tell Caio in one line and offer to run /design-eng:learn-taste review and /design-eng:learn-standards review."
fi

# throttle the sweep
stamp="$STATE/last-sweep"
if [ -z "$(find "$stamp" -mmin -20 2>/dev/null)" ]; then
  touch "$stamp"
  nohup "$ROOT/tools/sweep.sh" >/dev/null 2>&1 &
  disown 2>/dev/null || true
fi

python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.argv[1]}}))' "$ctx"
