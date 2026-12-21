// Pass a Playwright Page with an unsaved edit. readDraft must observe the real task.
const assert = require("node:assert/strict");

async function checkBar(page, readDraft, changes = []) {
    const button = (name) => page.getByRole("button", { name, exact: true });
    const options = button("Prototype Options");
    const reset = button("Reset");
    const handoff = button("Handoff");
    const panel = page.getByRole("dialog", { name: "Prototype Options", exact: true });
    const snapshot = await readDraft();
    assert.ok(snapshot != null, "Read the draft before testing its return path");

    const boxes = await Promise.all([options, reset, handoff].map((target) => target.boundingBox()));
    const screen = await page.evaluate(() => ({ width: innerWidth, height: innerHeight }));
    const center = (box) => box.y + box.height / 2;
    for (const box of boxes) {
        assert.ok(
            box &&
                box.x >= 0 &&
                box.y >= 0 &&
                box.x + box.width <= screen.width &&
                box.y + box.height <= screen.height,
            "All three controls should fit inside the viewport"
        );
        assert.ok(Math.abs(center(box) - center(boxes[0])) <= 1, "Keep the controls on one row");
    }

    await options.press("Enter");
    await panel.waitFor();
    await page.waitForFunction(
        () => {
            const active = document.activeElement;
            const surface = active?.closest('[role="dialog"]');
            if (!surface) return false;
            const a = active.getBoundingClientRect();
            const b = surface.getBoundingClientRect();
            return (
                a.top >= Math.max(0, b.top) &&
                a.bottom <= Math.min(innerHeight, b.bottom) &&
                a.left >= Math.max(0, b.left) &&
                a.right <= Math.min(innerWidth, b.right)
            );
        },
        null,
        { timeout: 3000 }
    );
    // Exercise real controls without reopening Options between changes.
    for (const [index, change] of changes.entries()) {
        await change(panel);
        assert.ok(
            (await panel.isVisible()) && (await options.getAttribute("aria-expanded")) !== "false",
            `Prototype Options closed after change ${index + 1}`
        );
    }
    await page.keyboard.press("Escape");
    await panel.waitFor({ state: "hidden" });
    await options.and(page.locator(":focus")).waitFor({ timeout: 3000 });
    assert.deepEqual(await readDraft(), snapshot, "Closing Options changed the draft");

    await handoff.click();
    await button("Back to Prototype").click();
    await handoff.waitFor();
    assert.deepEqual(await readDraft(), snapshot, "Handoff changed the draft");
}

module.exports = { checkBar };
