# Move the experience into the product

Use this for a readiness review or an explicit implementation request. In a review, report what you found without changing the product. For implementation, carry the living behavior record forward and verify the actual feature. Do not stop at a migration plan.

## Establish what must survive

Pin the reference build and destination revision. Read the active requirements, recent feedback, open decisions and replacements. Run the original task. Resolve conflicting expectations before treating the prototype as the authority. An experiment stays out of the default unless selected. List useful capabilities present only in the old product, even when absent from the prototype.

Find every caller of the old experience, including direct imports, deep links, alternative hosts and feature modes. Trace opening through closing, including effects on mount. For each entry point, record who can act, which data it reads, what a confirmation affects, what survives reopening and what must never change. Record the proposed replacement and proof still needed.

For example, a shared editor might have two different promises. Verify them in the destination before adopting them.

| Entry point | Commit | Cancel and reopen | Proof required |
| --- | --- | --- | --- |
| Settings | Save updates the shared default after review | Cancel preserves the prior revision | Reopen through another authorized consumer. Check inherited and fixed values separately. |
| One report | Apply changes only the current report | Cancel restores the report draft | Reopen the report. Verify no shared settings write. |

Seeing the same control in both places does not prove the same action belongs there.

## Re-evaluate implementation against the destination

1. Check current services, schema validators, loaders, caches, UI primitives and adjacent feature patterns again. An operation that was missing at prototype time may already exist. Trace both reads and writes. Document what remains proposed.
2. For each part, choose reuse, adaptation, replacement or retirement with a reason. Reuse product components first. Extend a shared capability when the need is genuinely shared and in scope. Keep product policy local. Rebuild tangled prototype code from the behavior cases. Do not port the demo host, toolbars, shortcuts for reviewers, fake data, generators, standalone packaging or test-only controls into the product.
3. Preserve stable identity, valid zeros, unknown fields, explicit choices equal to defaults, and the distinction between display order and stored order. Test the actual round trip. Keep view state out of domain writes. Check permissions, partial failure, stale revisions, duplicate retries and affected scope where relevant.
4. Connect the required read and write paths within scope. For a full implementation, follow the operation through the stack below. For a frontend-only request or an unavailable external dependency, name the gap and keep the simulation isolated. For an in-product trial, make the example reachable through the intended route with isolated data and no real writes. A component story cannot substitute for that path.
5. Keep any needed fallback functional. If retiring an old path, verify every caller can use the replacement first, then remove unused routes, imports, flags and dependencies within scope. Check rollback and existing data. A request to retire a path remains outstanding until removed or explicitly deferred.

## Follow the operation through the stack

For each [service promise](services.md), decide whether the product can already uphold it. Recheck every caller that can change the same data. A new UI on a legacy endpoint can still lose an edit if another writer silently drops the new field.

- **Existing capability.** Reuse the authorized operation, shared schemas and client. Confirm it preserves the promised scope and failure behavior. An endpoint with a similar name is only a lead.
- **Missing capability in scope.** Implement the smallest complete path across the necessary layers, including backend work. Update the project's conceptual API and shared contract, then the service and its callers. Use the existing authorization, validation, persistence, concurrency and event mechanisms. The authoritative writer, such as a server operation or local database transaction, must recheck the reviewed scope before committing even if the UI already checked it.
- **Changed data.** Test existing records and older writers. Plan schema compatibility, any backfill, rollout order and rollback before relying on the new fields. Keep implementation separate from applying a data migration, deploying or enabling a feature. Respect the requested scope for each.
- **Replace the simulation.** Connect the product client, handle invalidation and recovery, and run the [same outcome checks](checks.md#compare-the-operation-across-implementations) against isolated product infrastructure. Keep useful simulations in development and tests. Verify the shipped path neither loads mock handlers nor silently falls back to simulated success.

If the real operation disagrees with the prototype, compare both against the agreement. Identify a simulation error, an implementation gap or a product decision. Fix what is in scope. Record unresolved differences beside the affected behavior. A working interface with a missing required service is still incomplete.

## Prove behavior without freezing implementation

Compare the agreement, the [current Handoff](handoff.md#every-iteration-including-removals) and both running builds. Both builds can share the same bug. If returning to a saved result should stay quiet, two identical replays still fail. Preserve that case as a regression. A [review record](handoff.md#catch-a-skipped-review) cannot settle a disagreement.

Start with the [executable checks](checks.md) and the outcomes in the guide. If only a brief is available, identify its claims as supplied and name what you could not verify. Replay each agreed scenario against both builds using the same data, host size, theme and input. Keep the expected outcome independent of the test driver. Adapt selectors, setup and renderer probes. Compare the moving interaction and its end state. A native control can look different and still pass. A new overlay covering its target fails even if the totals and final screenshot match.

Include a hidden failure. For example, a drag producing dozens of updates should undo as one gesture. Escape in an input should dismiss that layer before the editor. After a canceled save, reopen and check a sibling entry. Choose cases that matter for this product.

Track each behavior ID against each affected host with its revision, observed result and evidence. Separate verified, discrepant, intentionally changed, deferred and unchecked. Distinguish a local fixture, a mounted app route, a signed-in environment and a real service round trip. A unit test proves none of the later stages by itself.

During implementation, move the maintained behavior checks to the destination's normal documentation and tests. Link the frozen reference. Keep active requirements in one place. Report remaining gaps separately from accepted release conditions. Include an exact way to reproduce the most consequential case without reconstructing the conversation.
