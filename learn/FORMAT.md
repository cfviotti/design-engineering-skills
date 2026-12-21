# Candidate format

One file per candidate in `learn/inbox/`, named `<first-seen date>-<lens>-<short-slug>.md`, for example `2026-12-08-design-dense-summaries-glanceable.md`. The slug names the root concern, not the screen it came from.

A candidate is one root concern, written as a rule, with every concrete case that drove it attached as an instance. Corrections that share a root are one candidate with several instances, never several candidates.

```md
---
lens: design            # design (UI and UX) or engineering
conversations: 1        # distinct sessions among the sources (count distinct session ids in `where`)
remarks: 1              # total corrections across all sources
first_seen: 2026-12-08
last_seen: 2026-12-08
flags: []               # any of: stated-general, narrow, recurred-after-kill, conflicts-with-profile
sources:
  - date: 2026-12-08
    where: claude | codex, project folder, short session id
    said: "the user's exact words, or a one-line description of their edit"
    context: what the agent had done that they corrected
---

**Root concern:** what the user cares about underneath these corrections, in one sentence. Use their words where they said it; otherwise mark it *inferred*.

**Candidate rule:** one strict sentence at the root's level that still predicts a concrete choice ("always", "never", a value, a token, a component).

**Instances:**
- The screen or file, what was wrong, and where the user landed. One line each, most recent first. These are evidence, not rules.

**Why:** The user's reason in their words, or a guess marked *inferred*.

**Check?** If a violation could be found by matching code (a lint rule, a token restriction, a test), say how. Otherwise "no".
```

## Flags

- `stated-general`: the user explicitly put it in general terms ("always", "never", "every", "in general", "anywhere"). Quote the words in a source.
- `narrow`: the root rests on one conversation and could not climb above the instance with confidence.
- `recurred-after-kill`: the same root was killed before; link the archived file.
- `conflicts-with-profile`: it contradicts an approved rule; name the rule.

## Lifecycle

- **Ready for review:** `conversations` is 2 or more, or the flag `stated-general` is set. Only ready candidates count toward the review nudge, and review shows only these unless asked for all.
- **Expires:** a candidate with `conversations: 1`, without `stated-general`, whose `last_seen` is more than 30 days old, moves to `learn/archive/` with `verdict: expired` (done by `tools/inbox.py expire`, run after every sweep). If its root comes back later, the new candidate links the expired file.

## Rules for writers (the live agent and the sweep)

- Only the user's taste. Every instance traces to something they said, edited, rejected or confirmed. Never add a candidate because it seems like good practice.
- Find the root before writing, with the ladder in METHOD.md. Never file a one-screen fix as its own rule.
- Never invent a why. Use their words or mark the guess *inferred*. A root that they did not state is *inferred* too.
- Before writing, look for the same root in `learn/inbox/` and `learn/archive/`. If it is in the inbox, add the instance and source there and update `conversations`, `remarks` and `last_seen`. If it was killed or expired, write a new inbox file that links the archived one; a killed root also gets `recurred-after-kill`.
- If it contradicts a rule in a profile, still write it, with `conflicts-with-profile`, and name the rule.
- Never edit the profiles. Only a review does that.
