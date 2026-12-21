// Test the example contract with disposable data. Run with node --test tools/test_reviewed_save.cjs.
const assert = require("node:assert/strict");
const { test } = require("node:test");
const { checkReviewedSave } = require("../skills/prototype/assets/check-reviewed-save.cjs");

function stores({ keepOldReceipts = false, writeAll = false } = {}) {
    const rows = new Map(["North", "South"].map(name => [name, { minutes: 30, revision: 1 }]));
    const receipts = new Map();
    return {
        async read(store) {
            return { ...rows.get(store) };
        },
        async save(request) {
            const { store, requestId, minutes, revision } = request;
            const row = rows.get(store);
            const receipt = receipts.get(requestId);
            if (receipt) {
                assert.deepEqual(request, receipt.request, "Retry changed the original intent");
                return { status: "saved", revision: receipt.revision };
            }
            if (row.revision !== revision) return { status: "conflict" };
            const next = { minutes, revision: revision + 1 };
            for (const name of writeAll ? rows.keys() : [store]) rows.set(name, next);
            if (!keepOldReceipts) receipts.clear();
            receipts.set(requestId, { request: { ...request }, revision: next.revision });
            return { status: "saved", revision: next.revision };
        }
    };
}

test("accepts a retry before another save and a conflict afterwards", async () => {
    await checkReviewedSave(stores());
});

test("detects a stale acknowledgement even when the latest value survives", async () => {
    const fixture = stores({ keepOldReceipts: true });
    await assert.rejects(checkReviewedSave(fixture), /Old retry must report the intervening save/);
    assert.equal((await fixture.read("North")).minutes, 15);
});

test("detects writes outside the reviewed scope", async () => {
    await assert.rejects(checkReviewedSave(stores({ writeAll: true })), /An unrelated store changed/);
});
