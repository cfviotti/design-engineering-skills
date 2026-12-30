---
name: seam-check
description: Review a change in progress, branch or PR for problems across a seam. Use for duplicated decisions, assumptions about another layer, or shared behavior shaped around one caller. Check both sides together, across repositories or inside a single package. Reports first. Only an explicit `seam-check fix` authorizes fixes to confirmed findings in scope. Design a new interface with carve. Use a review skill for a general code review.
{{CLAUDE_INVOCATION}}---

# seam-check

A seam is where one side owns a fact or mechanism and another uses it. This can be a store and a component, an API and its client, or two layers of one package. Here **user** means the calling code. Look for a user guessing what the owner knows or promises, and an owner hardcoding what one user wants.

Report in plain language. Change nothing unless explicitly called as `seam-check fix`.

## 1. Scope

For a branch or PR, compare with its merge base with the destination. Attribute changes against that base. Inspect the current destination separately in section 5.

Honor a narrower scope such as a list of files. For work in progress include relevant staged, unstaged and new files. Distinguish them from commits and leave unrelated local changes alone. When two branches or repositories implement one behavior, review both together and number the findings once.

## 2. Find the seams first

Start from each changed fact, operation or assumption. Include changes to how an existing call is used. Stop at the affected decisions. An incidental call into unchanged code does not warrant a review of that module. If no seam is affected, say so in one line and stop.

{{SEAMS}}

List the owner and user for each affected seam before writing findings. Check both roles when a module owns a fact for one caller and uses another module underneath.

- Read the project's instructions, architecture and tests. Identify the supported entry point, such as an import subpath, route or selector. An internal export alone proves nothing. When versions differ, report separately what the installed caller runs and what the proposed combination would do.
- Follow changed owner behavior into affected callers even when their files did not change. Include relevant demos, examples, generated snippets and tests. When a caller changes, inspect what its owner actually guarantees.

## 3. The user side

Read changed user-side code line by line, plus each affected decision identified in section 2. Do not search by the owner's names only: the worst cases contain no name from the owner at all.

Treat U1 to U9 as leads. Check what the caller is deciding. A display rule can legitimately depend on display text even when an eligibility decision cannot.

1. It recomputes a value that the owner computes.
2. It predicts what the owner will do, instead of asking or being told.
3. It reads meaning out of the text of an id, a message, a label or a class name.
4. It guesses a value that the owner holds (a threshold, a size, a default).
5. It keeps a second copy of the owner's state, or a guard whose only job is to keep two copies in step.
6. It opens a second path to the owner for something that another path already carries.
7. It infers a state from a combination of other values, because the owner never states it.
8. It relies on a guarantee over time that the owner never promised: that the same object or the same id comes back, that events arrive in a set order, that something happens within a set time.
9. It passes the owner an option that the owner no longer has, or never had.

## 4. The owner side

Ask O1 to O7 for each changed public name, option, default, string or behavior.

1. Is it named for one user's meaning, or does it decide what an input means for that user?
2. Does it cover every case where it makes sense: every type, every input, every mode, every platform the owner supports? A missing case passes only if the gap is written down with a reason and the owner reports the case as unsupported instead of doing nothing.
3. Would a second, different user take it unchanged? Name that second user.
4. Does it still work when the optional parts are left out?
5. Does it accept an option that it then ignores?
6. Can every user that needs it reach it through the public surface named in section 2?
7. Does it encode one implementation's choice in a part that every implementation shares?

## 5. Check the combined behavior

Follow the action through the real caller's inputs, defaults and guards. Compare all writes, commands and notifications with the intended effects. A correct final value can hide an extra command. Two observers can also be legitimate.

- For stateful behavior, reach the same starting state by two relevant paths. Try the same action and explain any difference. Check a nearby case that should stay unchanged, such as a caller that omits the new option.
- Look for a responsibility that moved or a fix that landed on the destination since the merge base. Check what happens when both implementations run, even if the files merge cleanly. Prefer the working destination path unless you can demonstrate a missing guarantee. Check its supported cases. Ask about actual conflicts in intended behavior.
- Use the smallest safe test or trace that could disprove each claim. State what ran, where, and what was only inferred from code. When a real caller blocks the alleged failure, drop that claim. Keep a narrower risk only if you can name a supported path or documented guarantee at risk.

## 6. Write each finding

Give the file and line, the relevant U or O check or combined behavior from section 5, the assumption each side makes, and the observed or predicted consequence. Show one concrete input and the expected and actual outcomes. If you only traced code, give the predicted outcome and say so. Name the smallest fix and where it belongs. If it requires a new capability, explain why existing ones fall short and propose a neutral name.

Pair both sides of one problem in a single finding. Separate when the assumption first appeared from when it started breaking a supported use.

## 7. Sort the findings into three lists

Check the merge base before assigning responsibility. Put each finding in one list only, most consequential first. Working controls are evidence, never findings. Never turn a supported choice into a defect because a caller misuses it.

1. **Fix in this change.** Include new defects and regressions this change triggers in existing callers. An old assumption can cause a new failure. Show the before and after and address only the regression.
2. **Already present.** Record failures that occur the same way at the base and leave them alone. Making an existing problem easier to notice does not by itself cause it.
3. **Needs a decision.** Inspection alone never grants edit permission. When a fix depends on a product choice, a changed public contract or work outside the authorized edit scope, ask one question with a recommendation and reason. State if it blocks this change. Keep the finding here until decided. Leave this list empty if the contract or current destination already settles the decision. A hypothetical behavior change is no reason to block a release.

## 8. A fresh reader checks list 1

Give an independent reader the claims and the code without your reasoning. Use Opus or Sonnet where available. Split by independent behavior if needed. Give one reader both sides of every paired claim, including relevant unchanged callers and controls.

Ask the reader to try to disprove the consequence and attribution, cite the code and return confirmed, narrowed or unconfirmed. Narrow claims to the evidence and remove rejected ones. If independent review is unavailable, label the claims provisional and disclose the gap. Never count a self-check as confirmation.

## 9. The report

Put the report in the reply. Lead with the counts:

| | Raised | Confirmed | Narrowed | Removed |
| --- | --- | --- | --- | --- |

Count list 1 only. Raised counts claims before review. Mark unchecked verdicts as pending.

Then the three lists, then two short closing parts:

- **What this check could not see.** Any seam problem you know of that these steps did not lead you to. Report it as a finding in the right list, and name here the step that would have caught it.
- **Not done.** What was not checked, and why.

A report too long for a reply also goes in a git-ignored folder inside the project: its own notes folder where it has one, else `.seam-check/` at the repository root, ignored through `.git/info/exclude`. Never the temp folder.

## 10. `seam-check fix`

Run this only when the person who asked calls it, and only after a report from this skill is in the conversation and they have read it.

- Fix list 1 only, and only the findings that the fresh reader confirmed or narrowed. For a narrowed finding, fix only the part that the reader confirmed.
- Never touch list 2. Never act on a question in list 3 before it has an answer. A finding that depends on an open question waits with it.
- Reading a caller, dependency or second repository gives evidence only. Edit only authorized sources within the reviewed change. Fix generated or vendored behavior at its source. If that source is outside the edit scope, put the decision in list 3.
- Before adding, renaming or removing a public name, or changing its default or its behaviour, show the change and wait for a yes.
- Keep existing staged, unstaged and untracked work intact. Commit each isolated fix separately. If a commit would include existing work, leave the fix uncommitted and explain why. Never reset or stash someone else's work to isolate a fix.
- Stay on the branch that was checked, unless the person who asked wants a new one.
- Run the project's checks and repeat sections 2 through 5 on the affected behavior. Verify the original failure and the unaffected case. Report new findings without fixing them in the same run.
- Never push.

## Final check before you answer

1. The seams were listed with an owner and a user before any finding was written.
2. Changed code and affected decisions in unchanged callers were checked.
3. Every finding has a file and line, and says what a person using the product sees.
4. Paired findings are written once.
5. The merge base establishes cause. The destination check covers overlapping changes.
6. Each question changes the proposed fix and carries a recommendation. Each blocker names a requirement the change would violate.
7. The counts distinguish independent review from unchecked claims.
8. No tracked file was changed, unless this is `seam-check fix`.
9. No em dash or en dash anywhere. The project's own rules win over this skill.

## Where the rules come from

- The two failures and the owner and user wording: the library and host rules in `carve`, widened to any seam.
- Finding the seams first, reading line by line, the three lists and the fresh reader: the first version of this check, run on a library branch and the app branch that uses it. It raised 22 findings and the fresh readers removed 2.
- Signs 7 to 9, owner questions 5 to 7, the entry point rule, differences from upstream, pairing, ordering by what a person sees, and a recommendation on every question: gaps that the same run showed.
