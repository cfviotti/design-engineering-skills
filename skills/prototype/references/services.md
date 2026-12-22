# Prototype an operation

Start with what someone needs to accomplish. A manager wants to change the shipping cutoff for one store and know which orders will be affected before committing. Today's app might save immediately. What would a reliable review require?

## Separate the promise from the implementation

1. **Describe the desired outcome first.** Name the actor, action, affected records, exceptions and visible consequence. Include one thing that must stay unchanged. Ask what a user should be able to predict before committing. A screen, click or animation rarely needs an operation of its own.
2. **Find the project's conceptual API.** Look for its domain docs, existing operations and shared types. Trace a real caller through the client, validation, authorization, storage and downstream effects as far as available. Record discrepancies and the revision you checked. If there is no such document, use the project's vocabulary and capture only the relevant behavior in the prototype. Leave product docs alone during exploration.
3. **Explain the gap.** Label each relevant capability **existing** (cite the implementation and what you verified), **proposed** (needed by the intended flow) or **experimental** (one possibility under evaluation). Split an existing read from a proposed write. Keep unknowns visible. Preserve genuine product constraints such as ownership, access and data integrity. Challenge incidental limits such as today's endpoint shape. When a limit matters, show a case where removing it changes the user's decision.
4. **Define what must hold.** Use ordinary language for the operation, inputs, output, who is allowed to act, what changes together, side effects and recovery. Keep technical details such as payloads, error codes and request keys in tests or private engineering notes. Reuse existing definitions. Extend the contract only where the experience needs more.

Before borrowing an example, state what the user authorizes in the project's own terms. Keep the example's test idea. Leave out its entities, identifiers and policies unless the brief or the product calls for them.

For example, the existing **read cutoff** returns the effective value and whether it follows the default. A proposed **review cutoff** shows which orders would change without updating them. **Save reviewed cutoff** must verify that the reviewed scope still holds. If an order leaves and another joins, an unchanged count cannot justify saving. An experiment might let the manager exclude individual orders. Keep the normal path and experimental choices distinct.

**What happens to the next matching item?** Test the answer against the receipt and a fresh read.

- **One batch.** The manager applies a change once to orders 11 and 12. Order 13 arrives afterward. Only 11 and 12 change. If 13 replaces 12 before the action, never silently apply it to the new list.
- **Recurring rule.** The manager saves a rule for future orders. For a rule effective on save, an order arriving between preview and save stays untouched. The next matching order after save follows the rule.

If the brief leaves this open and the choice changes the outcome, ask which behavior is intended. Record the open decision in Handoff. A preview alone authorizes neither action.

## Keep the real client path where it matters

Choose the boundary the reviewer needs to trust. Follow the destination and local preferences, then the shared stack defaults. Implement only the adapters the task needs.

| Situation | Exercise | Simulate |
| --- | --- | --- |
| Existing HTTP client | Actual hooks, cache, request encoding, response parsing and error mapping | Intercept the request at the network boundary. Share handlers across browser and integration tests where supported. |
| Future HTTP capability | A small client following the destination's conventions and validation | Model the proposed operation behind a thin request handler. Label any invented behavior. |
| SDK, stream or injected service | Real consumer and subscription lifecycle | Use the supported provider, fake or emulator. Include ordering, disconnect and cleanup where relevant. |
| Downloaded HTML opened via `file://` or a restricted embed | The same user journey and domain behavior | Use an in-memory adapter. Bundle the required assets. Test offline with workers disabled. Record which transport checks this bypasses. |
| Server-owned guarantee | The operation, including other callers | Use an isolated server or emulator when testing real concurrency, durability or authorization. A simulation can explore the UI for those cases. |

Keep one stateful implementation of the simulated behavior per scenario. A handler translates transport data, calls that operation and maps its result. The feature never reads a scenario name to decide whether a save worked. Keep the prototype independent of production credentials, private data and live side effects.

Trace where each call actually runs. A browser worker cannot intercept a server-rendered page's initial fetch. For a server read and a browser write, use an isolated service both can reach or route both through the same server adapter. Sharing handler code across processes does not share state. Save, reload through the other runtime and check the result. Test isolation and missing handlers on both sides.

### Make interception safe to try

- Check the installed version and host capabilities. For a browser worker, verify the script URL, scope and permission to register on the actual host. Use an isolated origin or scope. Wait for startup before mounting consumers. If setup fails, stop with a useful explanation or enter an explicitly isolated offline mode. Never fall through to the live service.
- Route requests to a dedicated test destination. Reject unmatched API traffic and allow only required assets. Check other paths such as uploads, background jobs, telemetry and notifications. Test a missing handler and failed startup. Keep the worker, fixtures and demo entry point out of the product build.
- Check how the client interprets each failure. An unmatched request can reject in one runtime and return an HTTP error response in another. Verify that neither reaches the real service and that the interface shows a failure. A handler error must never look like a successful save, a business conflict or an empty list.
- Use one interceptor for a request. [Playwright routing can miss worker-intercepted requests](https://playwright.dev/docs/network#missing-network-events-and-service-workers). Observe the handler and UI together. Verify containment independently, for example with an isolated server that records unexpected requests. A silent browser route alone proves little.

## Make scenarios reveal mistakes

- Seed related records with stable IDs. Include a second dataset with different ordering, missing optional fields and an unaffected neighbor. Keep server state, local drafts and temporary display state distinct. Save through the actual interaction, discard the client cache and reread by ID. Define what survives navigation, reload and reset.
- Give each run or reviewer isolated state. Put controls for the useful failures in Prototype Options. Reset only the intended scope, including timers, active requests, fixtures and caches. Ignore late completions from old sessions. Changing a display option must not silently restart work.
- Choose failures that would change the design. Distinguish **nothing found** from **could not load**, **rejected before saving** from **saved but the response was lost**, and **still current** from **changed by someone else**. For asynchronous work, control completion order. Resolve B before A, retry, leave and return. Verify both state and feedback, including what must stay quiet.
- For consequential actions, record who owns the final decision and how to reconcile an unknown outcome. A disabled button alone cannot guarantee a single write. After a lost response, a new operation ID could repeat an action that already succeeded. For an unchanged intent with a supported idempotency key, retry with the original key. Otherwise reconcile the outcome before sending another write. Give a deliberate change of intent its own identity.

Link the user outcome to [executable cases](checks.md#compare-the-operation-across-implementations). Track the evidence separately for the simulation, real client, real operation and integrated host. At [migration](migrate.md), reconcile these promises with the current product again.
