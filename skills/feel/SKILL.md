---
name: feel
description: Motion and interaction feel for interfaces, from Emil Kowalski's skills under house rules. Animations, transitions, springs and easing, stagger and choreography, drag, swipe and sheet gestures, press and hover states, popover origin and tooltip timing, janky or dropped-frame animation, layout shift, removing excess motion, naming a motion effect, and making a web app feel native on a phone. Use when building interactions, guiding attention, illustrating change, adding, reviewing or removing motion, or when UI feels abrupt, slow or unresponsive. Static layout, type, color and copy go to look; a guidelines checklist goes to audit.
{{CLAUDE_INVOCATION}}---

# feel

Routes motion and interaction work to Emil Kowalski's skills, then applies the house rules below. You do the work the routed skill describes; this file only picks the skill and settles conflicts.

## How to route

0. If the user names skills, by bare name or in any spelling (`/{{PLUGIN}}:feel animate gestures`, `feel:animate`, `/{{PLUGIN}}:feel:animate`), use exactly those, in the order named, and skip the table: read each `{{V}}/emil/<name>/SKILL.md` in full. This is how several skills run in one message, since only one slash command is allowed per message. A named skill from the other router (`look:`, `feel:`) or `frame` is read from its own router's folder or run as its own skill. Then go to step 4.
1. Match the request to rows in the table. Most tasks match one; a build that coordinates several elements may add `choreograph`.
2. Read each matched `SKILL.md` in full and follow it. In full means the whole file, not its first lines. Links inside a skill are relative to its own folder. Before you design or write code, say in one line which files you read: `Read: animate, choreograph`. The router alone is not the skill: the rules are in those files.
3. Emil's skills name each other (`animate`, `review-animations`). Each one lives at `{{V}}/emil/<name>/SKILL.md`; read it there. The same skills are installed manual-only as `{{PLUGIN}}:feel:<name>` for the user to call one directly.
4. Apply the house rules over anything the vendor file says (his bounce of 0.1 to 0.3 becomes 0; his 0.95 to 0.98 press range becomes 0.97), then run the final check.

| The request is about | Skill |
| --- | --- |
| A "feel pass" on a screen or flow, motion asked for without saying where, or a new screen, flow or component being built | The motion pass below |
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

## Motion pass

1. Walk the whole interaction from intent through response, arrival and return. Include what appears, moves, leaves or settles around the control. Identify the moment where someone could lose their place or miss the result.
2. Read `{{V}}/emil/find-animation-opportunities/SKILL.md`. Apply its Gate **per moment**, using the audience and expected repetition of that action. A person can repeat one action all day and see another only once. If frequency is uncertain, say what you assumed. Skip the canned reply and implement what survives the Gate.
3. Name what each change accomplishes or why it stays instant. Use the motion rules below. Read `{{V}}/emil/animate/SKILL.md` for one element and `{{V}}/emil/choreograph/SKILL.md` when changes need to work together. Follow a matching recipe where available.
4. In the browser, watch the path at normal speed from the user's starting point. Can you follow the change and see the result without hunting, including on a small screen? Interrupt or reverse it where possible. Check keyboard and reduced motion separately. A final screenshot or a focus assertion alone cannot answer this. If you cannot observe motion, say what remains unchecked.
5. Briefly describe the important motion choices and what stayed instant. Avoid narrating every control.

Quick lookups: `{{V}}/emil/ui-cheatsheet.md` and `{{V}}/emil/performance-cheatsheet.md`.

Run only when the user names it: `learn-taste`. The vendor skills `break-ui` and `prototype` stay excluded. Use `look` for stress tests and variants, and `{{PLUGIN}}:prototype` for interactive product prototypes.

{{HOUSE_RULES}}
