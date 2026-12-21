import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { runInNewContext } from "node:vm";

const html = readFileSync(new URL("../apps/web/src/features/systems/individualidades/simplified-sheet.html", import.meta.url), "utf8");

function section(start, end) {
  const from = html.indexOf(start);
  const to = html.indexOf(end, from);
  assert.ok(from >= 0 && to > from, "Trecho ausente: " + start);
  return html.slice(from, to);
}

// Run the embedded loader with no browser, storage or network access.
function fixture() {
  const controls = {};
  const control = id => controls[id] ??= { style: {} };
  const statuses = [];
  const context = {
    document: { body: {}, querySelector: control },
    $: control,
    platformView: { id: "sheet" },
    repository: { kind: "cloud", read: async () => ({ data: null, revision: 0 }) },
    reportSaveStatus: status => statuses.push(status),
    updateStorageStatus() {},
    initialCharacter: () => ({ id: "sheet" }),
    stateIndex: () => new Map(),
    editableState: value => value,
    normalize: value => value,
    render() {},
    ready: false, dirty: false, blocked: false, pending: null,
    revision: 0, storageOK: true, baseline: null, db: { characters: [] }
  };
  const open = runInNewContext(
    section("async function load(){", "$('retryStorage').onclick") +
    section("async function openCloudSnapshot(){", "$('reloadFromCloud').onclick") +
    "\nopenCloudSnapshot", context
  );
  return { open, context, controls, statuses };
}

test("empty native sheet has no pending edit", async () => {
  const { open, context, statuses } = fixture();
  await open();
  assert.equal(context.dirty, false);
  assert.equal(statuses.at(-1), "saved");
});

test("initial read failure blocks editing until successful reload", async () => {
  const { open, context, controls, statuses } = fixture();
  const read = context.repository.read;
  context.repository.read = async () => { throw Error("offline"); };
  await open();
  assert.equal(statuses.at(-1), "error");
  assert.equal(controls.header.inert, true);
  assert.equal(controls.stage.inert, true);
  assert.equal(controls.deleteCharacter.disabled, true);
  assert.equal(context.document.body.inert, false);
  context.repository.read = read;
  await open();
  assert.equal(controls.stage.inert, false);
  assert.equal(controls.header.inert, false);
  assert.equal(controls.deleteCharacter.disabled, false);
  assert.equal(context.ready, true);
});

test("invalid reload preserves the active draft and its revision", async () => {
  const { open, context, controls } = fixture();
  await open();
  const draft = context.db;
  context.revision = 4;
  context.pending = draft;
  context.dirty = true;
  context.repository.read = async () => ({
    revision: 5, data: { characters: [{ id: "x" }, { id: "x" }] }
  });
  await open();
  assert.equal(context.db, draft);
  assert.equal(context.pending, draft);
  assert.equal(context.dirty, true);
  assert.equal(context.revision, 4);
  assert.equal(controls.stage.inert, false);
});
