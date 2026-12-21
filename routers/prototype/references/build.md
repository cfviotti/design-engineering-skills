# Match the product before building the first flow

## Establish the minimum compatible stack

Find the target app even when the prototype lives elsewhere. Inspect the relevant instructions, manifest and lockfile, build and styling configuration, component catalog and one representative neighboring feature. Check one real call site. A library accepting two framework versions does not tell you which one the app runs.

Record a short compatibility note in the project's engineering notes. Keep internal paths out of a shared guide. Include the source revision, how to reproduce the build and these decisions.

| Check | Evidence to collect | Decision it changes |
| --- | --- | --- |
| Runtime and tools | Resolved framework, renderer, types, build and styling versions | Match the app's major versions. Pin compatible dependencies even if the starter defaults to newer ones. |
| Product surface | Entry points, navigation, available content area, themes, fonts, menus and portals | Reproduce the constraints that affect the task. Test inside the shell, including narrow and short windows. |
| Reuse | Shared and domain components, supported imports, stories, tokens, class helper, existing data hooks and schemas | Use the real controls and domain conventions. Follow the app's styling restrictions throughout. |
| Ownership | A neighboring feature's folders, state, queries, validation and tests | Mirror the boundaries you actually need. Avoid generating empty layers from a generic template. |

If the destination is unknown, ask for it when that changes the build. For a standalone idea, record a provisional stack and the assumptions to revisit. Never claim compatibility you could not check.

## Choose components and motion

Resolve **components** and **animation** separately. A product might specify one and leave the other open. Respect its framework, versions, design system and import boundaries in both the prototype bar and product. Verify the actual lint rules and an existing import. A library using a dependency internally does not make it an approved public entry point.

- **A product with wrappers.** Use the public wrapper for a dialog, even when it contains shadcn/ui. If the wrapper lacks an interaction, look for a supported composition, extension or isolated substitute. Do not bypass it by copying another dialog. Check the built feature for disallowed imports and duplicate controls.
- **An unconstrained React prototype.** Start with [shadcn/ui](https://ui.shadcn.com/docs) for controls, Tailwind for styling and [Motion-Primitives](https://github.com/ibelick/motion-primitives) for suitable animated patterns. If no platform is prescribed, use a compatible React and TypeScript setup. Bring in only the pieces the task calls for.
- **A specific unmet need.** Identify the missing behavior before considering [ReUI](https://reui.io/), [Magic UI](https://magicui.design/) or [Aceternity UI](https://ui.aceternity.com/). Pick an established compatible component. Inspect its source, license, dependencies, focus, theme and motion. Keep one design language. Skip unrelated effects and extra providers. Do not install an entire collection for one control.

Prefer [Motion for React](https://motion.dev/docs/react-installation) (`motion/react`, formerly Framer Motion) for UI animation, including transitions between states, gesture feedback, layout, sequencing and interrupted exits. Keep stable keys. Respect existing motion policy, reduced motion and keyboard input. Never animate the same property on the same element with two engines.

Use CSS for UI motion only when it has a concrete advantage. For example, a library popover can own its CSS exit and focus lifecycle while Motion reveals a newly selected panel inside. A CSS state selector can handle a native press before hydration. Use the target's allowed styling path. A familiar snippet alone is no reason to choose CSS.

For a **standalone animated illustration**, put scoped CSS and keyframes inside the SVG file. Give it a useful still state and honor reduced motion within the file. Test it in its real embedding context. Use interactive SVG with React or JavaScript when a gesture, live data or app state actually drives the drawing.

## Reuse a package that is not published

Prefer a supported workspace dependency or a pinned published version. When redistribution is permitted within the intended audience, a local package works too.

1. Export the package from an identified revision to an ignored directory inside the private prototype. Build or pack it using its documented tooling. Include required tokens, fonts, presets, types and peer dependencies. Record the revision and a reproducible preparation command. Do not depend on an unrelated checkout's build output or copy fragments by line number.
2. Use its public entry points. Verify a single compatible runtime, generated styles and required providers. Open a real control with a portal, focus handling or theme switching. Check the compiled artifact under the product's actual layout constraints.
3. When reuse genuinely fails, isolate the smallest substitute behind the same public behavior. Name the missing capability, observable differences, replacement and check needed. A missing component does not justify changing the styling system. Respect stricter project rules.
4. Check what the delivered bundle exposes, including source maps, fixtures and local paths. An ignored source directory alone does not keep bundled internals private. Never include private packages or examples in public skill material.

Recheck actual imports, new styles, dependency versions and duplicate controls after the first working slice and when the feature grows. Installing a design system proves nothing about how much of it the screen uses.

## Simulate the service, exercise the feature

Follow the target's existing boundaries. For example, the host supplies identity and permissions, a feature hook calls the service, the domain computes the result, and UI displays it. The demo alone owns scenario selection, fixtures, reset, artificial delays and failure injection. A second consumer should be able to mount the feature without the demo bar. Prove that with a small independent consumer when reuse across hosts is part of the question.

- Trace what the current service really accepts and preserves. Mark future operations as proposed. Design for the intended task even when today's backend lacks an operation.
- Route the real user action through a replaceable service using the intended request, response and errors. Simulate state changes by stable identity. Make reopening read the resulting state. Keep unsaved drafts, saved data and transient view state separate. Avoid success screens wired directly to a fixture name.
- Use synthetic data that fits the schema and has relationships. Change the shape as well as the count. A second dataset with different names, ordering and missing optional fields should work without editing feature code.
- Pick failures that expose the design. Try an empty start, a crowded workspace, an unsuccessful save, stale data or permission loss as appropriate. Control latency and ordering. Distinguish fresh work from an immediate return. A late response after reset or navigation must not change the new session.
- Make simulated effects explicit in the prototype shell and guide. Keep customer copy about the intended outcome. Verify the mock path makes no real mutations, uploads or notifications.

## Make experiments comparable

Keep the normal start intact. Put optional examples and alternatives outside the product surface, with reproducible starting data. Use the same task, content, viewport and input across alternatives. Change one decision, reuse the rest and isolate drafts where the rules differ. Explain what switching preserves or resets. Preserve an accessible reference revision before a large redesign.

Test real journeys in the built app using the project's browser runner, such as Playwright. Drive by visible names and actions. Assert the visible outcome, affected records and an unaffected neighbor. Include keyboard, back, cancel, undo, retry and reopening where meaningful. Check real pointer paths, changing density, overflow and motion visually. A screenshot cannot show whether rapid input causes flicker or a later response overwrites a draft.

## Make the next edit work in either client

At the prototype root, use the project's existing agent instructions. For an independent project, keep one short maintenance note and point both clients to it through their normal project instructions. For example, put this in the prototype's AGENTS.md and reference it from CLAUDE.md. Replace the examples with real paths and commands. Do not overwrite unrelated instructions or change the target product's global guidance.

> For a prototype edit, open the current task, read the affected entries in src/guide and reproduce the problem. Keep the behavior, examples, automated checks and embedded Handoff together in this change. Remove obsolete advice. Run the documented verification command and check the built example before sharing. See the project README for the target revision, preparation, test commands and the boundaries of the mock service.

This also works when a later editor lacks the plugin. Record assumptions close to the behavior they affect. Avoid depending on the original chat, a personal configuration or a session hook to explain how to maintain the prototype.
