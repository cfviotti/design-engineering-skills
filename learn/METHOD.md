## How the learning loop works

A correction can reveal a preference. Capture it as a suggestion. Nothing becomes a rule until the user approves it in a review.

- **Inbox:** `{{REPO}}/learn/inbox/`, one file per candidate, format in `{{REPO}}/learn/FORMAT.md`. Candidates are never rules. Never apply them.
- **Archive:** `{{REPO}}/learn/archive/`, reviewed candidates with their verdict (`kept` or `killed`, plus the user's reason).
- **Profiles (the only rules):** `{{REPO}}/profiles/design-profile.md` and `{{REPO}}/profiles/engineering-profile.md`.
- **Capture** is optional. With learning enabled, the live agent writes a candidate when the user corrects it, and a background sweep reads new transcript text (Claude Code and Codex) at session start and before compaction.
- **Review** is prompted when 24 or more candidates are ready: seen in two or more conversations, or stated in general terms by the user. Candidates from one conversation that do not come back within 30 days expire on their own.

## The five signals

| Signal | Example |
| --- | --- |
| Explicit correction | "No, semi-transparent shadow, not a border" |
| Silent edit | The user changed `duration: 400` to `200` in a file the agent wrote |
| Repeated nudge | "Smaller." then "Still too big." then "Ok": record where they landed |
| Revert or rejection | "Undo that", picking variant B over A, deleting what the agent added |
| Confirmed non-obvious choice | "Yes, keep the icon outside the button", when a fresh agent might do otherwise |

Skip what is not taste: functional bugs, and corrections to the agent's understanding of the task.

## Finding the root

The user corrects instances, but they are reacting to something underneath. Each candidate is that underlying concern, written as a rule, with the corrections attached as instances. Climb this ladder for every correction before writing anything:

1. **Instance.** What exactly did they change, reject or confirm, and where did they land?
2. **Effect.** What was wrong for the person using it, or for whoever reads or maintains the code? Prefer their words ("hard to associate with the box", "breaks the reading flow", "can't tell which is the proposal").
3. **Reach.** Would the same objection hold on another screen, component or codebase? Name the kind of thing it covers: dense summaries, clickable cards, motion on a canvas, copy in chips.
4. **Stop rung.** Climb while the rule still predicts a concrete choice that a fresh agent would otherwise get wrong. Stop one rung below a platitude. "Make it clear", "good UX" and "clean code" are too high; "the dice icon sits next to the percentage" is too low.
5. **Fit.** Does an existing candidate's root already explain it? Then it is a new instance there. When two candidates turn out to share a root, merge them.

A root they did not state themselves is *inferred*. One instance supports only a tentative root: keep it close to the instance and flag `narrow`. Several instances from different screens or conversations let it climb.

For example, a reader might move a unit next to its value and put a warning beside the field that needs fixing. A possible shared preference is to keep information beside the thing it explains. Check that interpretation with the reader before adding it to a profile.

## Mode: review (`/{{SKILL}} review`, or when prompted)

1. Read the inbox files whose `lens` is **{{LENS}}** and that are ready (`conversations` of 2 or more, or the flag `stated-general`). With `review all`, read every one. Sort by `conversations`, then `remarks`, highest first. Say in one line how many are not ready yet.
2. Present one table: #, root concern (mark *inferred*), candidate rule, instances (how many, plus the one or two that show it best, each with the user's words), conversations, flags, and your recommendation: keep, narrow, kill or make a check.
3. Ask the user for verdicts in one line, for example `keep 1 3, narrow 2 to forms only, kill 4 5, check 6`. "Narrow" can mean a lower rung of the same ladder; say which rung you would pick. Answer their questions; do not write anything yet.
4. On their verdicts:
   - **keep / narrow:** write the rule into `{{PROFILE}}` under the matching section, strict wording, with `Why:`, up to two instances as `Examples:` (screen and what was wrong), and an HTML comment holding the date and their words. Rewrite an existing rule stricter instead of duplicating it.
   - **check:** propose the exact lint rule, token restriction or test, plus a one-line rule in the profile. Implement it only in the project it belongs to and only when they say so.
   - **kill:** no profile change.
   - Move every reviewed file to `{{REPO}}/learn/archive/`, adding `verdict:`, `reviewed:` (date) and `reason:` to its front matter.
5. Show the profile diff. Profiles, inbox entries and archived decisions stay local. Never commit or publish them.

## Mode: prune (`/{{SKILL}} prune`)

Read `{{PROFILE}}` and propose merges for duplicates, fixes for contradictions and stricter wording for vague rules. Propose, then stop; write only what the user approves.

## Mode: sweep (run by the background job; also `/{{SKILL}} sweep` by hand)

Input: a digest of new transcript text. For each correction that matches a signal, climb the ladder in "Finding the root", then add it as an instance to the candidate with that root, or write a new candidate per `FORMAT.md`. Then tidy the inbox:

- Merge candidates that share a root into one file (keep every source and instance), and ask before removing the redundant file in a manual review.
- Recount `conversations` (distinct session ids in `where`) and `remarks` on every file you touched.
- Set `stated-general` where the user's own words are general; set `narrow` where the root rests on one conversation.
- Never delete a source or an instance, and never touch the profiles or the archive's verdicts.

Finish with one line: how many candidates were added, updated and merged.

## Mode: resort (`/{{SKILL}} resort`, after the format or the ladder changes)

Rewrite every inbox candidate of both lenses into the current `FORMAT.md`: climb the ladder for each, merge candidates that share a root, attach every former candidate as instances of its root, and recount. Keep every source and quote; nothing is dropped, only regrouped. Finish with one line: candidates before and after, per lens, and how many are ready.

## Hard rules

1. Only the user's taste. Never add a rule because it seems like good practice.
2. Never invent a why. Mark guesses *inferred*, roots included, and get them confirmed in review.
3. Propose, then stop. Write to a profile only what the user approved.
4. A check beats a sentence when a violation can be matched in code.
5. Write for an agent that was not there: name the component class, value, token or file; no "like we discussed".
