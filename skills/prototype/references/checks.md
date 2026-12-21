# Make the behavior runnable

Leave the next implementer tests they can execute, along with the reason each outcome matters. Capture every meaningful behavior you can reliably check in code. Use the project's existing tools. Choose the smallest test that can actually observe the promise. Add a second layer when it catches a different failure.

## Decide what would fail

| Promise | Good place to catch a regression | What to assert |
| --- | --- | --- |
| A fixed cutoff stays fixed even when it equals today's default | Domain unit test | After changing the default, the fixed store keeps its original value and an untouched store follows the change. |
| Saving preserves the choice | Integration test with the service boundary | Save, discard the in-memory draft and read the response back by ID. Preserve the source of the value, zero, unrelated settings and scope. Try a rejected update. |
| Reviewers can explore safely | Browser test in the built artifact | Edit, open Handoff, return, cancel and reopen. Check the draft, focus and unaffected record. Fail on an unexpected write or network request. |
| Feedback appears once per successful operation | Browser interaction test with a controlled clock or events | Start a fresh operation, observe onset, overlap and final state, navigate away and return. Assert no second entrance. Repeat with interruption and reduced motion. |
| A warning remains readable beside its target | Visual regression and geometry assertions | Use a stable fixture, fonts and viewport. Check the warning does not overlap the active target. Inspect captures before accepting a new baseline. Check visibility before the runner scrolls a target into view. |
| A host can reuse the feature | Integration or end-to-end test per entry point | Exercise the actual route's permissions, save or local apply, cancellation, reload and unrelated data. Keep simulated and real-service results separate. |
| Future changes keep the agreed stack | Existing type, lint, formatting, dependency and build checks | Check resolved versions, allowed imports and styling rules in the feature. A formatter can enforce formatting only. |

## Work from a counterexample

Suppose **S1** means that choosing **Custom** at the same numeric value still overrides the default. The following is one possible test using Playwright. Use the product's actual roles and fixtures. The two helper calls below represent the project's normal setup and a second actor's action.

```ts
test("S1 keeps a deliberate choice equal to the old default", async ({ page }) => {
    await openStores(page, { sharedCutoff: 30, inheriting: ["North", "South"] })
    await page.getByRole("button", { name: "Edit North" }).click()
    await page.getByRole("radio", { name: "Custom" }).check()
    await page.getByRole("spinbutton", { name: "Minutes" }).fill("30")
    await page.getByRole("button", { name: "Save" }).click()
    await expect(page.getByRole("status")).toHaveText("Saved")
    await changeSharedCutoff(20)
    await page.reload()
    await expect(page.getByRole("row", { name: /North/ })).toContainText("30")
    await expect(page.getByRole("row", { name: /South/ })).toContainText("20")
})
```

Stopping at "Saved" would miss the defect. If the promise is visual, assert the user-visible result as well as any event or underlying data. If the renderer changes, replace the probe and replay the same scenario. Avoid assertions about component names, CSS strings or drawing calls as the only proof of a behavior.

## Compare the operation across implementations

For service-dependent behavior, define the expected outcome once, independently of either implementation. Drive the same cases through the simulator and the destination's operation against isolated test data. Change setup, authentication, transport and field mapping as needed. Keep the intent, observable response and stored consequences the same. Never compute the expected answer from the mock. A missing implementation stays pending.

For example, [S3 in Handoff](handoff.md#worked-example) assumes the user must review again after a newer edit. The [runnable Node example](../assets/check-reviewed-save.cjs) takes a driver with two functions. Seed North and South at 30 in a fresh isolated fixture for each run. Return independent snapshots from `read`. Map only an actual revision conflict to `conflict`. Pass the original request identity and revision through unchanged.

```js
const { checkCurrentRetry, checkReviewedSave } = require("./check-reviewed-save.cjs")
// These fixture helpers create fresh stores per test and clean them up after the callback.
for (const fixture of [simulatedStores, integrationStores]) {
    test(fixture.name + " retries the current change", () => fixture.run(checkCurrentRetry))
    test(fixture.name + " S3 retries after another edit", () => fixture.run(checkReviewedSave))
}
```

The example deliberately ignores the first acknowledgement. It catches a service that replays an outdated success and one that writes twice with a new revision. It does not drop network traffic, exercise another actor's permissions or count external effects. Where those matter, test the client losing the response after commit, a second actor changing scope, and the actual number of downstream effects at their owners. Test rejection before commit separately. Preserve the draft and verify the recovery someone sees.

Adapt the case to the agreed contract. Some systems replay the original receipt and require a separate status read. In that case check that the UI reconciles with the latest state. Do not impose the example's conflict policy, field names, language or test runner on the product.

## Keep the checks useful

- **On the first path**, create a documented verification command that works from a clean checkout. Include build and applicable project checks, domain cases and at least one real journey through the built artifact. Mock the service rather than the controls under test. Pin or seed variable data. Use actual user actions, explicit state and a controlled clock instead of sleeps.
- **On a correction**, first reproduce the failing behavior. Save the reproducer as a test where possible. Run it against the previous failure and the fix. Pair each trigger with the case that must stay unchanged. A test that would pass with the bug still present needs a better assertion.
- **On each iteration**, update tests with the agreed outcome. Exercise the normal start and any affected variants, embedded Handoff links, return path, reset and keyboard. Inspect differences before regenerating snapshots. Recheck the surrounding journey. Never update expected values to silence an unexplained failure.
- **At delivery**, connect each behavior ID to a stable test name, command and scenario, or an exact manual check if necessary. Record environment, result and version. Avoid publishing private paths, secrets, raw logs or test data in a shared guide. Show a concise human explanation and keep detailed evidence in the project. A check that did not run stays unverified.
- **At migration**, run the same user actions against the prototype and each actual destination. Keep the expectation. Replace setup, selectors, drivers or visual baselines only when the new host requires it. Add real integration checks as real services replace mocks.

Some questions still require judgment. A test can prove that a panel opened within the viewport. A person must still try the task to see whether they noticed it and understood its consequence. Record both when both matter.
