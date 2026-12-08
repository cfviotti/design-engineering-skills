# Candidate format

One file per candidate in `learn/inbox/`, named `<first-seen date>-<lens>-<short-slug>.md`, for example `2026-12-08-design-raised-surfaces-shadow.md`.

```md
---
lens: design            # design (UI and UX) or engineering
seen: 1                 # how many separate times this came up
first_seen: 2026-12-08
last_seen: 2026-12-08
flags: []               # any of: narrow, recurred-after-kill, conflicts-with-profile
sources:
  - date: 2026-12-08
    where: claude | codex, project folder, short session id
    said: "Caio's exact words, or a one-line description of his edit"
    context: what the agent had done that he corrected
---

**Candidate rule:** one sentence, strict ("always", "never", a value or token), at the level proposed below.

**Why:** Caio's reason in his words, or a guess marked *inferred*.

**Level:** instance, class or universal, with one line on why that level.

**Check?** If a violation could be found by matching code (a lint rule, a token restriction, a test), say how. Otherwise "no".
```

Rules for writers (the live agent and the sweep):

- Only Caio's taste. Every candidate traces to something he said, edited, rejected or confirmed. Never add a candidate because it seems like good practice.
- Never invent a why. Use his words or mark the guess *inferred*.
- Before writing, look for the same idea in `learn/inbox/` and `learn/archive/`. If it is in the inbox, update that file: add the source, raise `seen`, update `last_seen`. If it was killed before (it is in `learn/archive/` with `verdict: killed`), write a new inbox file that links the archived one and carries the flag `recurred-after-kill`.
- If it contradicts a rule in a profile, still write it, with the flag `conflicts-with-profile`, and name the rule.
- Never edit the profiles. Only a review does that.
