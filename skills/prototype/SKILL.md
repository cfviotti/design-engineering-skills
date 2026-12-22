---
name: prototype
description: Build or iterate a high-fidelity interactive prototype, explore future APIs with realistic mocks, review a prototype handoff, or migrate an agreed experience across the product stack. Use for working demos and deciding which behaviors and tests should carry over. For static mockups, layout comparisons alone or routine product changes, use the relevant design or code skill directly.
{{CLAUDE_INVOCATION}}---

# Prototype

Give someone a real task they can finish without you explaining the controls. Give the next implementer enough evidence to reproduce the experience even if they discard the code.

**Every prototype ships with a living Handoff, starting with the first working build.** Keep its size proportional to the behavior. Use the [standard prototype bar](references/bar.md) for the stable frame and project-specific options. A single interaction can fit in one short entry. Read [the handoff guide](references/handoff.md) when creating, revising or reviewing one. In an older prototype, add a missing guide on the first requested iteration and mark inherited assumptions.

**Turn behavior into executable checks.** Read [what to automate](references/checks.md) for every build, iteration and migration. Write the tests with the feature. Link behavior IDs to runnable evidence. The guide explains intent and judgment that a test alone cannot convey.

**Design for the task the user wants to make possible.** When a flow depends on a service, read [services and the conceptual API](references/services.md) before choosing a mock, changing the operation or migrating it. Inspect what exists, identify what the experience needs and make any difference explicit. A missing endpoint can be a design opportunity. A promise made by a simulation remains unverified in the product.

Check the plan against the delivery format and the moment a change takes effect. Could someone run the demo exactly as delivered? A double-clicked HTML file must work without a server or service worker. Could the receipt promise a change before it takes effect, or a retry accidentally perform a second action? Trace a concrete example before answering.

## Pick up the right work

- **New prototype.** Identify the user, the decision the prototype should help settle, what happens today and a task that would expose a bad design. Read [the build guide](references/build.md) before scaffolding. State the destination, what you will reuse, what you will simulate and the first thing the user can try.
- **Iteration.** Open the current version at the reported state. Read the active requirements, past decisions and relevant tests. Recheck [the target stack](references/build.md#choose-components-and-motion) before introducing a control or animation. Reproduce the issue before changing anything. Trace what else uses the same behavior. Preserve the user's other decisions. A question about a design calls for reasoning. A request to try an alternative can leave the original available.
- **Migration or readiness review.** Read [the migration guide](references/migrate.md). Assess if asked to assess. For implementation, follow the agreed behavior through the necessary layers, including missing backend capabilities within scope. A working prototype grants no permission to enable real writes, publish or remove another route.

When a session changes, resume from the project's handoff, current source and actual running version. Reconcile newer feedback against them. If they disagree, identify which observation or decision changed. Do not silently turn a bug into the new requirement.

For a plan, question or read-only assessment, read the relevant guides before recommending tools or behavior. Mark which facts came from the brief, which you verified and which are proposals. An existing HTTP client tells you nothing about the app's cache library. A review before saving need not add a separate confirmation step. If the repository is unavailable, label product behavior unverified and omit repository citations. Leave the project, guide and delivery untouched. Apply the build and critic steps only to work you actually build or change.

## Bring in the relevant skills

Use the project's instructions, then matching local rules, then the plugin defaults. Read `{{ROOT}}/house-rules.md` for interface work and open stack choices, including API mocks. Read `{{ROOT}}/house-rules-code.md` for code. For each applicable row below, read `{{ROOT}}/skills/<name>/SKILL.md` and follow its routing, including the relevant underlying files. Apply each relevant pass once per change. If a house rule points back here, continue where you were. No separate invocation from the user is needed.

| When | Use it for |
| --- | --- |
| New task, changed decision or repeated confusion about the same outcome | `frame` to resolve the problem and success signal. Reuse an existing brief. |
| Choosing a boundary between feature, host, service or shared package | `carve` to decide who owns the fact or action. Respect the prototype's isolation. |
| Building or reshaping an interface | `look` for visual direction, hierarchy, copy, layout and stress states in the rendered flow. |
| New or changed interactions | `feel` for input, continuity, interruption and reduced motion. Include the motion pass that `look` requests. |

Use `comms:write` if installed when explaining a tradeoff, writing the handoff or reporting results. Otherwise explain the action, consequence, scope and uncertainty in the words the user sees. The workflow works without Comms.

## Iterate around the task

1. Build one complete path through the intended product context. Include a meaningful consequence and a way to recover. Use the destination's stack and controls. Keep demo scenarios, variants, reset and **Handoff** in a separate prototype bar. Keep **Prototype Options** open while the reviewer adjusts multiple settings. Close it when they dismiss it.
2. Use it from the normal starting point with no shortcuts. Before a consequential action, can someone tell what will change, for whom, what stays untouched and what happens on return? Change the flow if an explanation in the guide is carrying the interface.
3. For a consequential fork, give a recommendation, the strongest objection and a concrete case that distinguishes the options. Ask about the decision that changes the experience. Continue independent work. When feedback repeats, trace the failure back to the decision the user could not make. Check earlier steps. Ask yourself what would still confuse someone after your proposed fix. A louder confirmation may leave the real problem intact if the person never chose what they were confirming.
4. Update the behavior, rationale, motion, examples, checks and Handoff in the same iteration. Retire superseded behavior. Run a targeted regression and replay the surrounding journey on the built artifact. Check the default as well as an alternative you changed.
5. When the house critic rule applies, have a fresh reviewer try the goal first, without a click script or an explanation of the solution. Follow the house critic rules. Then give them a targeted failure case. Fix the finding at its cause or say what remains. If independent review is unavailable, say so and perform the task yourself.

Before calling an update ready, run the relevant checks, resolve discrepancies and verify the embedded guide against the actual build. Use the [review check](references/handoff.md#catch-a-skipped-review) to catch unreviewed edits. Keep working builds usable throughout. Handle the review yourself. Give the user the entry point, a task worth trying, the change in behavior and any simulated or unverified boundaries. If sharing was requested, verify that exact version, working links and intended access after upload. Keep private context out of the deliverable.
