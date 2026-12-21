---
name: seam-check
description: Checks a branch or pull request for seam problems and reports them without changing anything. A seam is any place where one side owns a fact or a mechanism and another side uses it (a library and an app, a backend and a frontend, a shared component and a screen, a store and a component, a package and its caller, an API and its client, or two layers inside one package). It finds the user side working out again what the owner already knows, and the owner side hardcoding one user's meaning. Use when asked for a seam check, to check a branch or PR for facts worked out twice, for duplicated logic across a boundary, or for a library, API or shared module that was shaped around one caller. `seam-check fix` then fixes only the confirmed findings the branch itself added. Designing a new interface goes to carve; a general code review goes to a review skill.
{{CLAUDE_INVOCATION}}---

# seam-check

A seam is any place where one side owns a fact or a mechanism and another side uses it. The side that owns it is the **owner**. The side that uses it is the **user**. Two things go wrong at a seam, in opposite directions:

- **The user works the fact out again.** It then holds a second answer, and the two drift apart.
- **The owner builds in a meaning that only one user needs.** It then fits that one user and no other.

This skill reads a diff, finds both, and reports them. It changes nothing unless it is called as `seam-check fix`.

In this file, "user" always means the side of a seam that uses a fact. The human who called the skill is "the person who asked".

Write the report in plain language. The reader may not have followed the work.

## 1. Scope

The default scope is the diff of the current branch against its merge base with the branch it will merge into. Never diff against the tip of that branch: it has moved, and its new commits read as your changes.

The person who asked may name another scope: a pull request, a list of files, or several branches.

When the work spans two repositories or two branches (a library change and the app change that uses it), check them together as one piece of work. Give the report one numbered list for both.

## 2. Find the seams first

Before looking for problems, list the seams the diff crosses. For each one, name the owner and the user.

- Read the project's own docs on boundaries first (an architecture file, a contract, an `AGENTS.md`). Where they name an owner, they are right and this skill is not.
- Look inside each package too. A seam between two layers of one package counts: an engine that holds a state and a drawing layer that reads it, a store and the component that shows it.
- Demos, examples, generated docs snippets and tests are users of the code they exercise. Check them as users.
- One piece of code can be on both sides. A package is a user of the library under it and an owner to the app above it. Check it in both directions.
- Say what "public" means for each owner: the surface its users actually reach. That is the package entry point they import, the route and its response shape, or the store's exported selectors. A name exported from an inner package is not public if the entry point does not pass it on.
- Count a seam only where the diff touches the fact or the mechanism on one side of it. A plain call into unchanged code is not a seam for this check.

If the diff crosses no seam, say so in one line and stop.

## 3. The user side

Read every piece of user-side code that the diff adds or changes, line by line. Do not search by the owner's names only: the worst cases contain no name from the owner at all.

For each piece, ask: does this work out something that the owner already knows or decides? The signs, U1 to U9:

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

For every public name, option, default, user-facing string and behaviour that the diff adds or changes on the owner side, ask O1 to O7:

1. Is it named for one user's meaning, or does it decide what an input means for that user?
2. Does it cover every case where it makes sense: every type, every input, every mode, every platform the owner supports? A missing case passes only if the gap is written down with a reason and the owner reports the case as unsupported instead of doing nothing.
3. Would a second, different user take it unchanged? Name that second user.
4. Does it still work when the optional parts are left out?
5. Does it accept an option that it then ignores?
6. Can every user that needs it reach it through the public surface named in section 2?
7. Does it encode one implementation's choice in a part that every implementation shares?

## 5. Differences from upstream

List only the places where the branch goes against the branch it will merge into: it breaks a rule that upstream states, or it undoes a fix that upstream made. Ordinary new behaviour does not belong here. These are product decisions, so each one goes to list 3 as a question.

## 6. Write each finding

Each finding has:

- the file and line;
- which sign or question it matched (U1 to U9, O1 to O7);
- the fact that is worked out twice, or the meaning that is hardcoded;
- whether the owner already offers what the user needs;
- if it does not, a neutral name for what the owner should offer, in a form that the owner sends with each change (an event, a callback argument, a field in the response) instead of one the user must poll or work out;
- what a person using the product sees when this goes wrong. If nothing is visible today, say so, and say what would make it visible;
- where the fix lands: inside code the branch already changes, or in a new capability on the owner's side.

Pair the findings. When a user-side finding and an owner-side finding are one problem seen from both sides, write them as one finding with one fix. A paired finding goes in list 1 when the branch added either half; say which half was there before.

## 7. Sort the findings into three lists

1. **Added by this branch.** Fix here. Order the list by what a person using the product sees, worst first.
2. **There before this branch.** Name it and leave it. Check each one against the merge base before you put it here or in list 1.
3. **Needs a decision.** Ask each one as a question, with the answer you recommend and one line of reason. A question with no recommendation is not finished. Keep here only what is truly the call of the person who asked: product behaviour, a change to a public name, a difference from upstream (section 5), whether to put a case off, and any fix that needs a change in owner code outside the scope that was checked. Decide the rest yourself and file it in list 1.

## 8. A fresh reader checks list 1

Give list 1 to a fresh reader with no context: a subagent on Opus or Sonnet, set explicitly. It gets the claims and the code, and none of your reasoning. Its default answer for each claim is "not confirmed", and it changes that only when it can point to the file and line.

It returns one verdict per claim: confirmed, narrowed (true in part, and it says which part) or not confirmed. Remove what it cannot confirm. Rewrite what it narrowed.

Run one reader per repository or per large package, at the same time.

## 9. The report

Put the report in the reply. Lead with the counts:

| | Raised | Confirmed | Narrowed | Removed |
| --- | --- | --- | --- | --- |

All four columns count list 1 only. "Raised" is list 1 before the fresh reader checked it.

Then the three lists, then two short closing parts:

- **What this check could not see.** Any seam problem you know of that these steps did not lead you to. Report it as a finding in the right list, and name here the step that would have caught it.
- **Not done.** What was not checked, and why.

A report too long for a reply also goes in a git-ignored folder inside the project: its own notes folder where it has one, else `.seam-check/` at the repository root, ignored through `.git/info/exclude`. Never the temp folder.

## 10. `seam-check fix`

Run this only when the person who asked calls it, and only after a report from this skill is in the conversation and they have read it.

- Fix list 1 only, and only the findings that the fresh reader confirmed or narrowed. For a narrowed finding, fix only the part that the reader confirmed.
- Never touch list 2. Never act on a question in list 3 before it has an answer. A finding that depends on an open question waits with it.
- When the fix needs something new on the owner's side, add it to the owner under the neutral name from the finding, then use it. Do not write around the gap on the user's side. Change owner code only inside the scope that was checked; an owner outside it (another repository, vendored or generated code) makes the finding a question in list 3.
- Before adding, renaming or removing a public name, or changing its default or its behaviour, show the change and wait for a yes.
- Make one commit per finding, so that each can be reverted on its own.
- Stay on the branch that was checked, unless the person who asked wants a new one.
- Run the project's own checks after the fixes, then run sections 3 and 4 again on what you changed. A fix can add a new seam problem: report any new finding, and do not fix it in the same run.
- Never push.

## Final check before you answer

1. The seams were listed with an owner and a user before any finding was written.
2. The user-side code was read line by line, not searched by name.
3. Every finding has a file and line, and says what a person using the product sees.
4. Paired findings are written once.
5. Every item in list 2 was checked against the merge base.
6. Every question carries a recommendation.
7. A fresh reader checked list 1, and the counts say how many it removed.
8. No tracked file was changed, unless this is `seam-check fix`.
9. No em dash or en dash anywhere. The project's own rules win over this skill.

## Where the rules come from

- The two failures and the owner and user wording: the library and host rules in `carve`, widened to any seam.
- Finding the seams first, reading line by line, the three lists and the fresh reader: the first version of this check, run on a library branch and the app branch that uses it. It raised 22 findings and the fresh readers removed 2.
- Signs 7 to 9, owner questions 5 to 7, the entry point rule, differences from upstream, pairing, ordering by what a person sees, and a recommendation on every question: gaps that the same run showed.
