---
name: feel
description: Motion and interaction feel for interfaces, from Emil Kowalski's skills under house rules. Animations, transitions, springs and easing, stagger and choreography, drag, swipe and sheet gestures, press and hover states, popover origin and tooltip timing, janky or dropped-frame animation, layout shift, removing excess motion, naming a motion effect, and making a web app feel native on a phone. Use when adding, fixing, reviewing or removing motion, or when UI feels off, slow, laggy or unresponsive. Static layout, type, color and copy go to look; a guidelines checklist goes to audit.
{{CLAUDE_INVOCATION}}---

# feel

Routes motion and interaction work to Emil Kowalski's skills, then applies the house rules below. You do the work the routed skill describes; this file only picks the skill and settles conflicts.

## How to route

0. If the user names skills, by bare name or in any spelling (`/{{PLUGIN}}:feel animate gestures`, `feel:animate`, `/{{PLUGIN}}:feel:animate`), use exactly those, in the order named, and skip the table: read each `{{V}}/emil/<name>/SKILL.md` in full. This is how several skills run in one message, since only one slash command is allowed per message. A named skill from the other router (`look:`, `feel:`) or `frame` is read from its own router's folder or run as its own skill. Then go to step 4.
1. Match the request to rows in the table. Most tasks match one; a build that coordinates several elements may add `choreograph`.
2. Read each matched `SKILL.md` in full and follow it. Links inside a skill are relative to its own folder.
3. Emil's skills name each other (`animate`, `review-animations`). Each one lives at `{{V}}/emil/<name>/SKILL.md`; read it there. The same skills are installed manual-only as `{{PLUGIN}}:feel:<name>` for the user to call one directly.
4. Apply the house rules over anything the vendor file says (his bounce of 0.1 to 0.3 becomes 0; his 0.95 to 0.98 press range becomes 0.97), then run the final check.

| The request is about | Skill |
| --- | --- |
| Building one animation or transition | `{{V}}/emil/animate/SKILL.md` |
| Several elements moving together: staggered lists, entrances, view swaps | `{{V}}/emil/choreograph/SKILL.md` |
| Drag, swipe, fling, sheets, swipe to dismiss, drag to reorder | `{{V}}/emil/gestures/SKILL.md` |
| Press and hover states, popover origin, tooltip timing, transitions versus keyframes, general polish | `{{V}}/emil/emil-design-eng/SKILL.md` |
| Springs, momentum, materials and depth in Apple's manner | `{{V}}/emil/apple-design/SKILL.md` |
| An animation that is janky, stutters or drops frames; which property to animate | `{{V}}/emil/animation-performance/SKILL.md` |
| Content that jumps as fonts, images or data load | `{{V}}/emil/fix-layout-shift/SKILL.md` (ask before it installs anything) |
| The app feels slow or has too much motion | `{{V}}/emil/remove-animations/SKILL.md` |
| Where motion is missing and should be added | `{{V}}/emil/find-animation-opportunities/SKILL.md` |
| Audit and plan improvements to a codebase's motion | `{{V}}/emil/improve-animations/SKILL.md` |
| Review motion code in a component or change | `{{V}}/emil/review-animations/SKILL.md` |
| The name of an effect someone describes | `{{V}}/emil/animation-vocabulary/SKILL.md` |
| A web app that should feel native on a phone | `{{V}}/emil/mobile-native/SKILL.md` |

Quick lookups: `{{V}}/emil/ui-cheatsheet.md` and `{{V}}/emil/performance-cheatsheet.md`.

Run only when the user names it: `learn-taste`. Not routed: `break-ui` and `prototype` (look owns stress tests and variants).

{{HOUSE_RULES}}
