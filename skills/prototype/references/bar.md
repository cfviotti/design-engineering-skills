# The prototype bar

Recognizable from one prototype to the next. The user should always know where to change the setup, restart or find the handoff. The product below should look like the product someone would ship.

## One quiet row

```text
◇ Prototype  /  Scenario name                  [☷ Prototype Options ⌄]   ↺   │   ▤ Handoff
```

- Reserve a single 44 px row above the product. Use a quiet neutral surface, one hairline boundary, 12 to 16 px outer padding, 8 px control gaps, 32 px targets, 14 to 16 px icons and compact 13 px type. Align everything on one centerline. Respect larger target sizes required for touch. Use the host's type, controls and tokens. No second app header, promotional color wash or competing primary action.
- Lead with the same small prototype mark and **Prototype**, then the active scenario or variant in quieter text. Clarify simulation here when consequences could be mistaken for real ones. Put the full context inside Options. Never use real customer data to make the example recognizable.
- At the end, keep **Prototype Options** with a sliders icon and disclosure, **Reset** with a labeled restart icon, then a subtle separator and **Handoff** with a book icon. Keep Handoff visible. The controls stay put as options change. Reset restores this scenario's start. Protect edits with undo or an explicit discard decision. Do not reset unrelated preferences.
- Respond to the bar's container, including an embedded host. Shorten the summary first, then shorten the visible trigger to **Options**. Use named icons with tooltips as needed. Preserve the prototype identity and access to Handoff at 320 px. No wrapped toolbar. If the frame can be hidden, leave a discoverable way back.

## One entry point, any interior

Anchor a nonmodal popover below the options trigger in the prototype layer. It overlays the work area without resizing it and stays inside the visible host. For a handful of controls, use a small natural-width panel. For rich content, expand into a wide panel with named sections, optional search, navigation or a live example. A narrow container can use a single-column sheet. Keep one scroll area for the content and keep dismissal reachable in short windows. Let a pinned form scroll normally if it cannot fit. Keep the first match or empty state visible after typing, before any test runner scrolls to a result. Limit tooltips that repeat the label to icon-only states.

Let the caller supply real content, such as a list, thumbnail gallery, error simulator, timeline, editable dataset or nested layout. No fixed schema of switches. The shared shell owns placement, dismissal, focus, theme and sizing. The scenario owns its controls and state. For inputs and forms use normal dialog or popover semantics, never an ARIA menu of fields.

- **Keep Options open across changes.** Reviewers often want to combine settings. Update the preview in place when they switch scenarios, select an item, edit a value or submit an in-panel form. Selecting the active choice again keeps the panel open too. Preserve the search, scroll position, focus and other edits wherever they still apply. Show the active choice in the panel even when it covers the preview.
- Let the reviewer dismiss Options with the close button, the trigger, Escape or a click outside. A nested picker closes independently. If they click another field, respect its focus. Dismissing the panel leaves applied choices in place.
- Keep useful context visible. Group choices by what reviewers want to try. Mark the current choice and the default. Make reversible display changes live. Apply disruptive scenario changes deliberately and explain any lost edits before the action.
- Pointer press, open and close should feel anchored. Use the house popover treatment. Keyboard and reduced motion are immediate. Escape closes the innermost layer first. Restore focus to its trigger. Do not let a shortcut in the product fire while typing in Options.
- Handoff replaces or covers the work area without remounting the task. Name the return action **Back to Prototype**. Closing returns to the same draft. Following a scenario link is a separate action. Preserve or explicitly protect unfinished work.
- Test both extremes in the running artifact. Try two options, then a long searchable list with a form. Check focus, short windows, narrow embeds, zoom, reset and return with an unsaved edit. The product viewport must keep its position when the panel opens.

## Reuse across prototypes

Look for an existing shell in the allowed workspace first. Reuse or adapt it. Keep the frame independent of the example, with a slot for arbitrary controls, a scenario summary, reset behavior and an entry to the guide. Use a single source of truth for the active scenario. Keep dismissal in the shell. Give the options content a way to update the scenario without making it responsible for closing the panel.

For Playwright, copy the [bar check](../assets/check-bar.cjs) into the prototype's tests or adapt its assertions to the existing runner. The example expects the English accessible names above. Keep the check in the normal test command. Read real unsaved state from the feature. Supply two or more actions on actual options that finish on the original task. Each action must leave the panel open. Assert the visible effect of each choice in your own scenario. Run this in a narrow host as well as the normal layout.

```js
const { checkBar } = require("./check-bar.cjs")
const field = page.getByRole("textbox", { name: "Meeting Title" })
await field.fill("Discuss the launch")
await checkBar(page, () => field.inputValue(), [
    panel => panel.getByRole("checkbox", { name: "Show Weekends" }).check(),
    panel => panel.getByRole("checkbox", { name: "Show Holidays" }).check()
])
```

Add cases specific to the product. For an editor, also check selection, scroll and the undo stack. Test the actual reset scope using a second scenario. The helper checks the unsaved draft after dismissal and after returning from Handoff.
