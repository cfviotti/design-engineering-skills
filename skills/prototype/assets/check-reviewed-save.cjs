// S3 is one example policy. Supply an isolated, resettable store fixture.
// read(store) bypasses client caches and returns { minutes, revision }.
// save(request) returns { status: "saved", revision } or { status: "conflict" }.
// Let unexpected errors propagate. Do not translate every error to a conflict.
const assert = require("node:assert/strict");
const { randomUUID } = require("node:crypto");

async function initialSave({ read, save }) {
    const north = await read("North");
    const south = await read("South");
    assert.equal(north.minutes, 30, "Start with a fresh North fixture");
    assert.ok(north.revision != null && south.revision != null, "Read both revisions");
    const first = {
        store: "North",
        minutes: 20,
        revision: north.revision,
        requestId: randomUUID()
    };

    // The response never reaches the user. A separate reader confirms the commit.
    await save({ ...first });
    const committed = await read("North");
    assert.equal(committed.minutes, 20);
    assert.notEqual(committed.revision, north.revision);
    assert.ok(committed.revision != null);
    return { first, committed, south };
}

async function checkCurrentRetry(driver) {
    const { first, committed, south } = await initialSave(driver);
    const { read, save } = driver;
    const retry = await save({ ...first });
    assert.equal(retry.status, "saved");
    assert.equal(retry.revision, committed.revision);
    assert.deepEqual(await read("North"), committed, "Retry rewrote the original save");
    assert.deepEqual(await read("South"), south, "An unrelated store changed");
}

async function checkReviewedSave(driver) {
    // The first retry comes only after the intervening edit.
    const { first, committed, south } = await initialSave(driver);
    const { read, save } = driver;
    const second = await save({
        store: "North",
        minutes: 15,
        revision: committed.revision,
        requestId: randomUUID()
    });
    assert.equal(second.status, "saved");
    const latest = await read("North");
    assert.equal(latest.minutes, 15);
    assert.ok(latest.revision != null);
    assert.notEqual(latest.revision, committed.revision);
    assert.equal(second.revision, latest.revision);

    // A stale success can mislead a user even when the newer value survived.
    const stale = await save({ ...first });
    assert.equal(stale.status, "conflict", "Old retry must report the intervening save");
    assert.deepEqual(await read("North"), latest, "Old retry changed the newer revision");
    assert.deepEqual(await read("South"), south, "An unrelated store changed");
}

module.exports = { checkCurrentRetry, checkReviewedSave };
