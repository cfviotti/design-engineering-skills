---
name: look
description: Visual design and UX for interfaces, from Jakub Krehel's skills under house rules. Layout, spacing, grouping, hierarchy, typography, color and tokens, surfaces, radius, shadows, icons, interface copy, edge cases with worst-case data, component states, design variants, and ranked design reviews of a screen, a flow or a diff. Use when building or changing UI and the question is how it should look, read or be structured, or when asked to review a design. Motion goes to feel; a guidelines checklist goes to audit.
{{CLAUDE_INVOCATION}}---

# look

Routes interface design work to Jakub Krehel's skills, then applies the house rules below. You do the work the routed skill describes; this file only picks the skill and settles conflicts.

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

A new feature, flow, screen or page gets a frame first: run `{{PLUGIN}}:frame` before routing here (it sizes itself and skips small changes).

Animation, transitions, gestures and interaction feel are not routed here: `feel` owns them. When the work adds or reshapes a screen, flow or component, do the motion pass before you call it done: read `{{ROOT}}/skills/feel/SKILL.md` and follow its "Motion pass" section.

{{HOUSE_RULES}}

## What the inner files hold

Each inner file is a list of rules like the ones named here. This index is so you know what is in a file before you open it; it does not replace reading the file.

{{KREHEL_INDEX}}
