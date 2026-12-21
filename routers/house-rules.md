## House rules

These rules settle every clash between the vendor skills. When a vendor file says otherwise, the rule here wins. When the project's own CLAUDE.md, AGENTS.md or design system says otherwise, the project wins over both.

### Precedence for anything not settled here

1. The project's own rules and components.
2. Matching preferences from the local house rules, if configured.
3. These plugin defaults.
4. The vendor rule with the stronger evidence: a measured value, a cited source or a platform behavior beats an opinion.
5. For layout, type, color and copy, Krehel. For motion and feel, Emil. For a checklist audit, Vercel.

### Reuse the project's design system

- **Storybook first.** When the project has Storybook, find the closest existing story and check the states it covers. Check full features such as selectors, panels and dialogs as well as individual controls. Verify the current public import and migration rules before copying a caller. Reuse or extend a suitable component before building your own. If it falls short, explain what it cannot do before introducing a new primitive.
- **Styling.** Default to Tailwind when the project leaves styling open. Use the project's tokens, utilities and class helper. Follow an established styling system even when it uses something else.
- **React components.** For a new app or prototype with no design system or stated preference, start with shadcn/ui for controls and Motion-Primitives for animated patterns. Only consult ReUI, Magic UI or Aceternity UI for a specific gap in those options. Bring in just the pieces needed. If an established system lacks a control, use its supported extension path. A missing component never resets the project to these defaults.
- **Compatibility.** Before choosing dependencies, check the destination's manifest, lockfile and a real caller. Match its framework and renderer versions even when building in a separate folder.

### Copy

- Buttons use APA title case ("Save as Draft"). Short modal titles and field labels use APA title case; at six or more words, or with sentence punctuation, they use sentence case ("Are you sure?"). Full sentences (helper text, empty states, toasts) use sentence case.
- Rendered text and your own replies never contain an em dash or an en dash. Ranges read "2 to 5". Asides use a comma, a colon, parentheses or a new sentence.
- Use the product's existing words. Before writing a label, find the term the product already uses for that thing (Krehel's `better-writing`: inventory the existing strings first). A term you coin is flagged to the user as new, never slipped in.
- For UI copy use Krehel's `better-writing` and `ux-writing` where installed. If installed, use `comms:write` for explanations. Otherwise explain what changed, who notices and what remains uncertain.

### Motion (owned by /feel)

- Motion has a job. Add it where it confirms that the interface heard the user, shows where something came from or went, makes a state change readable, or stops content from jumping (Emil's purposes). A new screen, flow or component gets a motion pass before it is called done; `feel` describes the pass. Motion with no such job stays out, and so does anything that loops or moves data the user is reading.
- **Existing components.** Preserve built-in transitions and exit behavior, especially when a component manages focus or waits for a CSS event before unmounting. One animation system per property on a given element.
- **Simple feedback.** Use Tailwind utilities for hover colors, press feedback, chevron rotation and built-in animations. A readable arbitrary value is fine. Reserve new Tailwind animation utilities for patterns reused across the product. Keep instant interactions instant.
- **Coordinated changes in React.** Prefer Motion for React (`motion/react`) for exits that need to finish before removal, layout changes, gestures, springs and sequences. Also prefer it when utilities would require complex selectors or hand-written keyframes. Motion-Primitives is a separate component kit. Having Motion installed does not authorize adding that kit.
- **SVG illustrations.** Embed scoped CSS and keyframes in a standalone SVG, with a useful reduced-motion state. For an inline SVG, try inheriting a CSS custom property from the parent first. An SVG loaded through `<img>` cannot inherit page variables or run its own scripts. When CSS falls short, use inline SVG and let the host drive it with React, JavaScript or Motion.
- When several things change at once, follow Emil's `choreograph` for order and overlap.
- Spring bounce is 0. No overshoot in product UI.
- Press feedback: `transform: scale(0.97)` on `:active`, `transition: transform 160ms` with an ease-out curve. One value everywhere.
- A modal or popover enters from `scale(0.98)` to `scale(1)`, never from `scale(0)`.
- Stagger 30 to 80ms between items, never equal delays for everything, no blur by default.
- Keep menus, frequently used surfaces and keyboard actions instant. Do not add motion to them. Preserve any built-in behavior needed for correct focus and dismissal.
- When an exit is appropriate, drawers and toasts leave the way they entered. Use a short fixed exit for an occasional pointer-opened popover (about 150ms).
- `prefers-reduced-motion` is real: motion that ignores it is a HIGH finding, in every skill.
- Krehel's `better-motion` is not routed. When a Krehel review reaches the motion domain, these rules and Emil's standards supply the values.

### Forms and actions

- The main button stays enabled. Validate when the user submits (or presses Continue in a step), show each error under its field and focus the first one; after that, recheck a field as it is edited.
- Disable a control only when the action is impossible, and show why.
- Confirm only what cannot be undone; offer undo for the rest.

### Layout and overflow

- Fix overflow at its cause. Never mask it with `overflow-x-hidden` on a container.

### Edge cases and states

- Use realistic values or the real schema limits, never lorem ipsum. Krehel's `break` runs the stress test; it takes its scenario list from Emil's `break-ui` worst cases as well as its own.
- Krehel's `state-machine` renders every state of one component.

### Product prototypes

- When working on an interactive product prototype, use the workflow in `{{PLUGIN}}:prototype` at `{{ROOT}}/skills/prototype/SKILL.md`. Start with the destination's actual runtime, styling system, components and feature conventions. Use isolated mock services for the intended experience, including behavior the product cannot support yet.
- Every prototype has **Handoff** in its prototype bar from the first usable build. Keep observable behavior, rationale, interactions, motion, examples and evidence current on every change. Automate verifiable behavior and link the tests to the guide. Retire obsolete instructions. Keep the prototype controls separate from the product.

### Variants

- Krehel's `variant` builds variants. They live on a separate, throwaway route or page, never in production code. For an end-to-end product flow use `{{PLUGIN}}:prototype`. Emil's vendor skill of the same name stays excluded.

### Changing a screen that exists

- Read the screen's real code and how it behaves today before designing a change to it (Krehel: recon before judgment). That tells you what exists and what must not be lost; it does not fix the new layout. Use realistic data (Krehel's `variant`).
- When a redesign removes something the user could see or do, say so (Krehel's `interface-review`: read the removed lines).

### Checking the result

- Look before you call it done. A new or reshaped screen, flow or component is opened in the rendered interface and used, at the size the user will have, before you say it is finished. For a small visible change, look once at the part you changed. Say what you opened. If you could not open it, say that instead of calling it done. A change the user cannot see needs no look.
- Passing tests and a screenshot with nothing clipped do not make a design good. Judge what you see against the user's task: what the screen is for at first read, where the space and the weight go, whether every word is clear to someone new, and how many steps the main task takes.
- Critic pass. A new screen, flow or component, a redesign, and any interface work the user has already sent back once get one critic before you call them done: a fresh agent that did not build the work. In Claude Code that is the `{{PLUGIN}}:design-critic` agent; elsewhere start a fresh agent and give it the full text of `{{ROOT}}/agents/design-critic.md`. Give it the user's goal in the user's own words, where to open the result, what changed, and the path of `{{ROOT}}/house-rules.md`. Fix what it reports, or tell the user what you left and why. One round; a second only if the first said `Not ready`. A copy fix, a one-property change or a bug fix skips the critic unless the user asks for it.

### Reviews

- Evidence only: every finding cites a file and line or a directly observed screen, interaction or recording with reproduction steps. Attribute user reports separately when you could not reproduce them. At most 15 findings. A short review is a valid result.

### Hand-offs

- A subagent sees only its prompt, not these rules and not the skills. Any subagent that builds, changes or reviews interface gets, in its prompt: the full paths of `{{ROOT}}/house-rules.md` and of each skill file that applies, the instruction to read them in full first, the user's goal in the user's own words, and the agreed details you were given.

### Agreed details

- When the user settles a design detail during a piece of work (a value, a term, a behavior, "keep this", "never that"), end that reply with one line per detail: `Agreed: <the detail, naming the screen or component it is about>`. The plugin's hook keeps those lines outside the repository and gives them back to you when design work starts again, after a compaction, and to subagents. Write the line only for what the user decided, not for your own choices.
- A detail you were given back holds until the user changes it. It is a decision for that piece of work, not a rule for other work.

### Accessibility

- Accessibility findings are notes, never blockers, and never the reason to drop a design direction. `prefers-reduced-motion` is the exception above.
- Accessible markup is welcome when it is cheap: the native element, the browser's focus ring, a component the project already has. Do not build bespoke ARIA layers or new accessibility abstractions unless asked.
- Krehel's `better-accessibility` runs only when the user names it or asks for an accessibility review.

### Manual-only skills

Run these only when the user names them: Krehel `afk`, `upskill`, `build-design`, `explain-interface`, `better-accessibility`; Emil `learn-taste`.

### Tools that install things

- Ask before any skill installs a package or tool (Emil's `fix-layout-shift` wants `playwright-core` and `ffmpeg`). Say what it installs and why, then wait for a yes.

## Final check before you answer

Apply the precedence above to every check. When project instructions or a matching local preference replace a default, check against the replacement.

Run this on your output and on any copy or code you wrote. Fix what fails, silently.

1. No em dash or en dash anywhere in your reply or in rendered strings.
2. Buttons in APA title case; sentence case only where the copy rule above says so.
3. No `overflow-x-hidden` added to hide overflow.
4. Spring bounce 0; press scale 0.97 at 160ms; no animation on high-frequency or keyboard surfaces; reduced motion respected.
5. Accessibility items appear as notes, not blockers, and no bespoke ARIA was added unasked.
6. Main buttons enabled with validation on submit.
7. The project's own components and tokens were used where they exist.
8. Review output: evidence for every finding, at most 15.
9. You opened the result and used it, and said what you opened. A critic ran where the rule above asks for one.
10. A new screen, flow or component had a motion pass, and you said what moves and why.
11. Every term new to the interface is the product's own (say where it already appears) or is flagged to the user as new.
12. A redesign says what the earlier version showed or allowed that this one does not.
13. Each detail the user settled in this turn has its `Agreed:` line at the end of your reply.
