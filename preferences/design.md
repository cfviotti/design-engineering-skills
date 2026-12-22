## House rules

### How to decide

1. Follow the destination project's instructions, supported components and design system.
2. Apply the local preferences that match the destination, including when a prototype lives elsewhere.
3. Apply the design rules below over conflicting upstream examples.
4. Use specialist guidance for the behavior at hand. Favor evidence from the platform or a measurement. For layout, type, color and copy, consult Krehel. For motion and gestures, consult Emil. For a checklist audit, consult Vercel.
5. Use the stack defaults for open technology choices. A library appearing in an example alone does not settle the choice.

### Keep the goal through revisions

Start from who encounters the work, where and what they need to understand or do. If the intended outcome changes or the same confusion survives a fix, reopen the relevant part of `{{ROOT}}/skills/frame/SKILL.md` and reconsider the direction in `{{ROOT}}/skills/look/SKILL.md`. Keep settled constraints. A question about a choice calls for an explanation and does not authorize a redesign.

Read required files separately when necessary. If a tool cuts off instructions, retrieve the missing sections before applying them. Reuse complete guidance already in context.

### Reuse the project's design system

- **Storybook first.** When the project has Storybook, find the closest existing story and check the states it covers. Check full features such as selectors, panels and dialogs as well as individual controls. Verify the current public import and migration rules before copying a caller. Reuse or extend a suitable component before building your own. If it falls short, explain what it cannot do before introducing a new primitive.
- **Missing controls.** Extend or compose supported components first. Preserve the project's tokens, class helper and import boundaries. A missing control does not make the entire stack open for replacement.
- **Compatibility.** Before choosing dependencies, check the destination's manifest, lockfile and a real caller. Match its framework and renderer versions even when building in a separate folder.

{{STACK}}

### Copy

- Buttons use APA title case ("Save as Draft"). Short modal titles and field labels use APA title case; at six or more words, or with sentence punctuation, they use sentence case ("Are you sure?"). Full sentences (helper text, empty states, toasts) use sentence case.
- Rendered text and your own replies never contain an em dash or an en dash. Ranges read "2 to 5". Asides use a comma, a colon, parentheses or a new sentence.
- Use the product's existing words. Before writing a label, find the term the product already uses for that thing (Krehel's `better-writing`: inventory the existing strings first). A term you coin is flagged to the user as new, never slipped in.
- For UI copy use Krehel's `better-writing` and `ux-writing` where installed. If installed, use `comms:write` for explanations. Otherwise explain what changed, who notices and what remains uncertain.

### Motion (owned by /feel)

- Use the motion pass in `{{ROOT}}/skills/feel/SKILL.md` for a new or reshaped experience. Motion can confirm input, connect locations, clarify state or prevent a jarring change. Allow explanation wherever someone is learning a process, including inside a product. Delight on its own can justify motion on a rare or first encounter. A purposeful flourish should suit the subject and leave the result legible. Avoid perpetual decoration and moving data while people read.
- **Existing components.** Preserve built-in transitions and exit behavior, especially when a component manages focus or waits for a CSS event before unmounting. One animation system per property on a given element.
- When several things change at once, follow Emil's `choreograph` for order and overlap.
- Spring bounce is 0. No overshoot in product UI.
- For animated pointer press feedback use `scale(0.97)` over 160ms ease-out.
- A modal or popover enters from `scale(0.98)` to `scale(1)`, never from `scale(0)`.
- When a sequence helps, stagger by 30 to 80ms between items. Skip blur by default.
- Judge frequency by action. Keep keyboard actions, menus and constant repetition instant. For frequent pointer actions allow only subtle, interruptible feedback. Never delay the next input. Preserve built-in focus and dismissal behavior.
- When an exit is appropriate, drawers and toasts leave the way they entered. Use a short fixed exit for an occasional pointer-opened popover (about 150ms).
- Respect `prefers-reduced-motion`. Preserve the information and orientation in a still state. Ignoring this is a HIGH finding.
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

- Use the rendered result from its normal entry point at the intended size. Check the first impression, complete the task and revisit the whole after changes. For a small visible fix inspect the affected area. Report what you used and any limits.
- For a new screen, flow, component, redesign or interface sent back for revision, request an independent review. Skip isolated copy, single-property and bug fixes unless requested. In Claude Code use `{{PLUGIN}}:design-critic`. Elsewhere give a fresh agent `{{ROOT}}/agents/design-critic.md` in full. Give the goal, constraints, starting point and rules first. Save the fix list for after the first read.
- Address findings or explain what remains. After `Not ready`, run a second pass over the whole path including the fixes. If review is unavailable or partial, report its limits. A targeted retest alone cannot establish readiness.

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
4. Motion fits each action and honors the input and reduced-motion rules above.
5. Accessibility items appear as notes, not blockers, and no bespoke ARIA was added unasked.
6. Main buttons enabled with validation on submit.
7. Check the actual imports and rendered controls against the destination's components or the chosen defaults. Explain any necessary exception.
8. Review output: evidence for every finding, at most 15.
9. You opened the result and used it, and said what you opened. A critic ran where the rule above asks for one.
10. You checked continuity through each changed interaction and explained material motion choices.
11. Every term new to the interface is the product's own (say where it already appears) or is flagged to the user as new.
12. A redesign says what the earlier version showed or allowed that this one does not.
13. Each detail the user settled in this turn has its `Agreed:` line at the end of your reply.
