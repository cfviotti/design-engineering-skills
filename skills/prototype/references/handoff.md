# A living Handoff for every prototype

Start it with the first working state. Give **Handoff** a place in the prototype bar in the same artifact. Keep it outside the proposed product. A small prototype can have one screen of notes. For a larger one, separate the task guide, interaction details and history, with direct links between them.

Use [the checks guide](checks.md) to turn each reliable expectation into a runnable test. Keep the reason and important expected behavior readable even when the test repeats them. Write the guide once in the project's maintained source. Render the guide from it. Avoid a separate manually updated copy. Put a short maintenance instruction beside the project entry point so a new session can find the source, build, tests and review command. Keep private implementation and migration notes separate from the guide people will share.

## What to show

1. **Try it.** Start with a user goal, what is simulated, what is safe to try and the default experience. Link directly to representative starting states in the artifact. Make example resets explicit. Opening the guide and returning restores the user's step, edits, selection, view and focus. Test it in the final container.
2. **Expected behavior.** Give each independently testable outcome a stable ID. Describe the starting state, action, visible result, effect on data, what stays unchanged and why. Include the exact words, layout limits, fallback or gesture details where they change the outcome. Keep technology choices out of these requirements unless the user experience depends on them.
3. **Interaction and motion.** Link to the relevant behavior. Record trigger and purpose, start and end, order, overlap, duration and easing, interruption, keyboard, touch and reduced motion. Record when feedback must be immediate or must never replay. Use a short clip, timed frames or a replayable example when sequence matters. Give stills enough context to show what changed.
4. **Evidence and open decisions.** Distinguish agreed behavior, an experiment someone can try, an unbuilt idea and a retired choice. Separately record what was observed, where, on which revision and what remains unchecked. A simulated pass is evidence about the simulation. Mark known discrepancies directly.
5. **Changes.** Keep the current instructions unambiguous. Move obsolete instructions and their rationale into history. For an intentionally replaced outcome, link old and new IDs. Never recycle an ID. Keep an ID when correcting an implementation to match the same intent.

## Connect the experience to the service

For a consequential behavior, use its ID to connect the user's action, the [operation](services.md) and the [checks](checks.md#compare-the-operation-across-implementations). Keep the visible guide readable. State what is simulated, who is affected and what recovery looks like. Keep private schema details, source locations and test commands in the project.

Track three independent facts. A behavior can be agreed, its supporting operation still proposed, and the browser check passing only against a mock. Name the environment for each result. If an operation changes, revisit dependent flows, examples, tests and recovery copy in that iteration. Avoid duplicating a separate API manual in Handoff.

## Worked example

**Try it** · A manager tries a new shipping schedule before applying it. Open the example with two stores. Both inherit a 30-minute cutoff. Every change stays in this demo.

**S1 · Keep my own cutoff** · Agreed. In North, choose **Custom**, enter 30 and save. Reopen. North shows **Custom** even though it still reads 30. Change the shared default to 20. South follows it. North stays at 30 until **Use Shared Default**. A manager who chose a fixed cutoff should never have it silently follow a later policy change.

**S2 · Preview without applying** · Experiment. Try 20 in the preview, then cancel and reopen. Neither store changes. Applying the preview to every store is an open decision.

**S3 · Retry after a newer edit** · Agreed in this example. North saves 20, but the reply is lost. Another manager then saves 15. Retrying the first change should explain that the setting changed, show the current 15 and keep the original 20 available for review. South stays untouched. The proposed reviewed save is simulated. The [retry case](checks.md#compare-the-operation-across-implementations) checks the response and stored value. Check the draft separately in the interface. Real service verification is pending.

**M1 · Confirm a fresh calculation** · Linked to S2. When a new calculation succeeds, trace the changed row's outline once over 240 ms, ease out, while the text updates immediately. Pointer and touch use the same cue. A new edit cancels it. Returning to saved results, keyboard use and reduced motion show the final state immediately. A failure leaves the old result labeled and offers retry. This cue distinguishes an update from a return.

**Evidence** · Example format only. Record the scenario link, revision, host, input, observed outcome and test or manual proof. Mark S1 pending until you actually change the default after reopening. A screenshot of 30 cannot distinguish an inherited value from a fixed one.

## Every iteration, including removals

- **Before editing**, read the affected IDs and the user's latest decision. Preserve the failure as a test or a reproducible manual case. If two outcomes look alike, continue until a later action distinguishes them. Do not rewrite the expected result just because the current build differs.
- **With the change**, update affected requirements, motion, reasons, examples, history and checks. Search other sections, alternate modes and linked material for obsolete names, values and instructions. Remove stale figures or recordings until replaced. Keep the current revision and historical observations distinct.
- **Verify three ways.** Compare the agreement with the behavior record. Compare the record with the running build, including a negative case. Then open the delivered copy and use its links, examples, return path and media. Check that the active IDs and links resolve and history cannot be mistaken for current guidance.
- **On handoff**, another person or agent should be able to start from the guide alone, reproduce an edge case and tell what is still an experiment. If they need chat history, put the missing behavior or reason in the source.

A change that affects only implementation can leave the prose intact after a check. A change that breaks an agreed outcome needs a fix or a visible discrepancy. A new review date cannot turn that discrepancy into agreement.

## Catch a skipped review

This is a reminder for the agent after running the behavior tests. It never requires the user to sign off. Use the project's existing check when available. Otherwise copy [check_handoff.py](../scripts/check_handoff.py) into the prototype's own tools directory. It uses Python 3.11+ and works offline. Run it from the project root. Choose the actual source files or directories covering the app, styles, scenarios, fixtures, guide, relevant assets, dependencies, build inputs and checks. Omit generated outputs, secrets and dependency trees. Keep the record outside the reviewed directories.

For example, after opening the build and performing the checks above, a project might record this review.

```sh
python3 tools/check_handoff.py review --inputs src examples handoff tests package-lock.json \
  --evidence "S1 passed in the local demo. North stayed at 30 after South followed the new default."
python3 tools/check_handoff.py check
```

Track `handoff-review.json` with the project. Run **check** before delivery. A changed file, addition or removal inside the chosen inputs requires another look. Check for new source roots too. The script cannot detect files outside its scope. When review is complete, run **review** with fresh evidence. Omit `--inputs` to keep the scope or supply the full replacement list. Then run **check** again.

Never run **review** automatically on build or as the fallback for a failed check. A matching record means only that the inputs match the last review. It cannot tell whether the behavior is correct, the guide is accurate or the reviewer actually tried the flow.
