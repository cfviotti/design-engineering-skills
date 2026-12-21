---
name: prototype
description: Build or iterate a high-fidelity interactive product prototype with realistic mock services, a living behavioral handoff and browser checks. Also use to move an agreed prototype into its target app or assess that migration. For a static mockup, a layout comparison alone or a routine product change, use the relevant design or code skill directly.
{{CLAUDE_INVOCATION}}---

# Prototype

Give someone a real task they can finish without you explaining the controls. Give the next implementer enough evidence to reproduce the experience even if they discard the code.

**Every prototype ships with a living Handoff, starting with the first working build.** Keep its size proportional to the behavior. Use the [standard prototype bar](references/bar.md) for the stable frame and project-specific options. A single interaction can fit in one short entry. Read [the handoff guide](references/handoff.md) when starting or changing one.

## Pick up the right work

- **New prototype.** Identify the user, the decision the prototype should help settle, what happens today and a task that would expose a bad design. Read [the build guide](references/build.md) before scaffolding. State the destination, what you will reuse, what you will simulate and the first thing the user can try.
- **Iteration.** Open the current version at the reported state. Read the active requirements, past decisions and relevant tests. Reproduce the issue before changing anything. Trace what else uses the same behavior. Preserve the user's other decisions. A question about a design calls for reasoning. A request to try an alternative can leave the original available.
- **Migration or readiness review.** Read [the migration guide](references/migrate.md). Assess if asked to assess. Change the product only when asked to implement there. A working prototype grants no permission to enable real writes, publish or remove another route.

When a session changes, resume from the project's handoff, current source and actual running version. Reconcile newer feedback against them. If they disagree, identify which observation or decision changed. Do not silently turn a bug into the new requirement.

For a question or a read-only assessment, answer from the supplied evidence and whatever you can inspect. State limitations. Leave the project, guide and delivery untouched. Apply the build and critic steps only to work you actually build or change.

## Bring in the relevant skills

Use the project's instructions, then matching local rules, then the plugin defaults. Read `{{ROOT}}/house-rules.md` for interface work and `{{ROOT}}/house-rules-code.md` for code. For each applicable row below, read `{{ROOT}}/skills/<name>/SKILL.md` and follow its routing, including the relevant underlying files. Apply each pass once. No separate invocation from the user is needed.

| When | Use it for |
| --- | --- |
| New task or changed user decision | `frame` to resolve the problem and success signal. Reuse an existing brief. |
| Choosing a boundary between feature, host, service or shared package | `carve` to decide who owns the fact or action. Respect the prototype's isolation. |
| Building or reshaping an interface | `look` for hierarchy, copy, layout and stress states in the rendered flow. |
| New or changed interactions | `feel` for input, continuity, interruption and reduced motion. Include the motion pass that `look` requests. |

Use `comms:write` if installed when explaining a tradeoff, writing the handoff or reporting results. Otherwise explain the action, consequence, scope and uncertainty in the words the user sees. The workflow works without Comms.

## Iterate around the task

1. Build one complete path through the intended product context. Include a meaningful consequence and a way to recover. Use the real stack and controls. Let mock services supply the future behavior. Keep previews, variants, reset and **Handoff** in a separate prototype bar.
2. Use it from the normal starting point with no shortcuts. Before a consequential action, can someone tell what will change, for whom, what stays untouched and what happens on return? Change the flow if an explanation in the guide is carrying the interface.
3. For a consequential fork, give a recommendation, the strongest objection and a concrete case that distinguishes the options. Ask about the decision that changes the experience. Continue independent work. When feedback repeats, reassess the whole task before another local adjustment.
4. Update the behavior, rationale, motion, examples, checks and Handoff in the same iteration. Retire superseded behavior. Run a targeted regression and replay the surrounding journey on the built artifact. Check the default as well as an alternative you changed.
5. Have a fresh reviewer try the goal first, without a click script or an explanation of the solution. Follow the house critic rules. Then give them a targeted failure case. Fix the finding at its cause or say what remains. If independent review is unavailable, say so and perform the task yourself.

Before delivery, verify the handoff against the build. Give the user the entry point, a task worth trying, the change in behavior and any simulated or unverified boundaries. If sharing was requested, verify that exact version, working links and intended access after upload. Keep private context out of the deliverable.
