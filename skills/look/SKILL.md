---
name: look
description: Visual direction, composition and UX for product screens, interactive explanations and presentations. Use for new designs, redesigns, variants, hierarchy, layout, typography, color, icons, copy, component states and visual reviews. Reconsider the whole when revisions still feel off. Routes to Jakub Krehel's skills under house rules. Motion goes to feel and a guidelines checklist goes to audit.
{{CLAUDE_INVOCATION}}---

# look

## Choose a direction before refining details

For new work or a challenged direction, start with `{{ROOT}}/skills/frame/SKILL.md`. Reuse the brief. Skip this step for a bounded fix or a review.

- Imagine the first view without a walkthrough. Choose what draws the eye, what the person should notice next and what can wait. Match the mood to the occasion and the destination.
- Where the composition is open, compare two approaches to that task before building one. Try changing what tells the story, such as a worked example versus a comparison. Choose the approach that makes the hardest relationship easiest to grasp. Use the user's chosen direction when settled. Build multiple variants only when requested.
- Make one deliberate visual choice specific to the subject. It could be the pacing of type, the shape of real data or an illustration that replaces a paragraph. If the same layout would fit unrelated content unchanged, check whether a familiar pattern helps the task or hides its meaning. Respect established conventions.

Check the rendered whole again after the specialist passes. Can the first view deliver what you chose, even before someone reads the details?

## How to route

0. If the user names skills, by bare name or in any spelling (`/{{PLUGIN}}:look better-ui variant`, `look:better-ui`, `/{{PLUGIN}}:look:better-ui`), use exactly those, in the order named, and skip the table: read each `{{V}}/krehel/<name>/SKILL.md` in full. This is how several skills run in one message, since only one slash command is allowed per message. A named skill from the other router (`look:`, `feel:`) or `frame` is read from its own router's folder or run as its own skill. Then go to step 4.
1. Match the request to rows in the table. Most tasks match one or two; a review matches its review row only, because the review skill loads the domain skills itself.
2. Read each matched `SKILL.md` in full and follow it. In full means the whole file, not its first lines. Links inside a skill are relative to its own folder. Before you design or write code, say in one line which files you read: `Read: better-layout, better-ui`. The router alone is not the skill: the rules are in those files.
3. Krehel's skills name each other (`better-layout`, `better-writing`). Each one lives at `{{V}}/krehel/<name>/SKILL.md`; read it there. The same skills are installed manual-only as `{{PLUGIN}}:look:<name>` for the user to call one directly.
4. Apply the house rules over anything the vendor file says, then run the final check.

| The request is about | Skill |
| --- | --- |
| Grouping, alignment, spacing, reading order, responsive structure, room for translated text | `{{V}}/krehel/better-layout/SKILL.md` |
| Type scale, font features, wrapping, truncation, punctuation | `{{V}}/krehel/better-typography/SKILL.md` |
| Palettes, semantic color tokens, color formats, contrast | `{{V}}/krehel/better-colors/SKILL.md` |
| Border radius, shadows, optical alignment, icons and icon states | `{{V}}/krehel/better-ui/SKILL.md` |
| Labels, buttons, errors, empty states, confirmations, voice | `{{V}}/krehel/better-writing/SKILL.md`, plus the copy rule below |
| Review of a screen, flow or whole interface | `{{V}}/krehel/better-interface/SKILL.md` |
| Review of a branch, pull request or uncommitted change | `{{V}}/krehel/interface-review/SKILL.md` |
| Stress test with worst-case data | `{{V}}/krehel/break/SKILL.md`, adding the scenarios in `{{V}}/emil/break-ui/SKILL.md` |
| Every state of one component on a throwaway page | `{{V}}/krehel/state-machine/SKILL.md` |
| Several variants of a component to compare and pick | `{{V}}/krehel/variant/SKILL.md` |
Run only when the user names them: `afk`, `upskill`, `build-design`, `explain-interface`, `better-accessibility` (same folder pattern).

For new or changed interactions, follow the motion pass in `{{ROOT}}/skills/feel/SKILL.md` through the complete experience.

{{HOUSE_RULES}}

## What the inner files hold

Each inner file is a list of rules like the ones named here. This index is so you know what is in a file before you open it; it does not replace reading the file.

{{KREHEL_INDEX}}
