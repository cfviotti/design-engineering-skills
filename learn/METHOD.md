## How the learning loop works

Corrections Caio makes are taste the agent did not have. This loop captures them without enforcing them. Nothing becomes a rule until Caio approves it in a review.

- **Inbox:** `{{REPO}}/learn/inbox/`, one file per candidate, format in `{{REPO}}/learn/FORMAT.md`. Candidates are never rules. Never apply them.
- **Archive:** `{{REPO}}/learn/archive/`, reviewed candidates with their verdict (`kept` or `killed`, plus Caio's reason).
- **Profiles (the only rules):** `{{REPO}}/profiles/design-profile.md` and `{{REPO}}/profiles/engineering-profile.md`.
- **Capture** happens two ways: the live agent writes a candidate when Caio corrects it, and a background sweep reads new transcript text (Claude Code and Codex) at session start and before compaction.
- **Review** is prompted when 24 or more candidates are waiting.

## The five signals

| Signal | Example |
| --- | --- |
| Explicit correction | "No, semi-transparent shadow, not a border" |
| Silent edit | Caio changed `duration: 400` to `200` in a file the agent wrote |
| Repeated nudge | "Smaller." then "Still too big." then "Ok": record where he landed |
| Revert or rejection | "Undo that", picking variant B over A, deleting what the agent added |
| Confirmed non-obvious choice | "Yes, keep the icon outside the button", when a fresh agent might do otherwise |

Skip what is not taste: functional bugs, copy specific to one screen, and corrections to the agent's understanding of the task.

## Mode: review (`/{{SKILL}} review`, or when prompted)

1. Read every inbox file whose `lens` is **{{LENS}}**. Sort by `seen`, highest first.
2. Present one table: #, what Caio said (best quote), candidate rule, why (mark *inferred*), level, flags, seen, and your recommendation: keep, narrow, kill or make a check. Recommend kill for anything seen once in a niche context; say which context.
3. Ask Caio for verdicts in one line, for example `keep 1 3, narrow 2 to forms only, kill 4 5, check 6`. Answer his questions; do not write anything yet.
4. On his verdicts:
   - **keep / narrow:** write the rule into `{{PROFILE}}` under the matching section, strict wording, with `Why:` and an HTML comment holding the date and his words. Rewrite an existing rule stricter instead of duplicating it.
   - **check:** propose the exact lint rule, token restriction or test, plus a one-line rule in the profile. Implement it only in the project it belongs to and only when he says so.
   - **kill:** no profile change.
   - Move every reviewed file to `{{REPO}}/learn/archive/`, adding `verdict:`, `reviewed:` (date) and `reason:` to its front matter.
5. Show the profile diff, then commit in `{{REPO}}` (local commit; push only if the repo already has a remote and Caio has pushed it before).

## Mode: prune (`/{{SKILL}} prune`)

Read `{{PROFILE}}` and propose merges for duplicates, fixes for contradictions and stricter wording for vague rules. Propose, then stop; write only what Caio approves.

## Mode: sweep (run by the background job; also `/{{SKILL}} sweep` by hand)

Input: a digest of new transcript text. For each correction that matches a signal, write or update an inbox candidate per `FORMAT.md`. Then tidy the inbox:

- Merge candidates that say the same thing into one file (keep every source), and delete the merged-away file.
- Add the flag `narrow` to a candidate seen once, in one niche context.
- Never delete a candidate's content and never touch the profiles or the archive's verdicts.

Finish with one line: how many candidates were added, updated and merged.

## Hard rules

1. Only Caio's taste. Never add a rule because it seems like good practice.
2. Never invent a why. Mark guesses *inferred* and get them confirmed in review.
3. Propose, then stop. Write to a profile only what Caio approved.
4. A check beats a sentence when a violation can be matched in code.
5. Write for an agent that was not there: name the component class, value, token or file; no "like we discussed".
