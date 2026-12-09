import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { canCreateSheet, normalizeSheetName } from "../packages/domain/src/core/index.ts";
import { createIndividualidadesInitialSheet, individualidadesRulesetSourceHash, progressionFromExperience } from "../packages/domain/src/systems/individualidades/index.ts";
import { createSheetCommandSchema, createSheetResultSchema, sheetNameSchema } from "../packages/contracts/src/core/index.ts";
import { individualidadesExperienceSchema, individualidadesInitialSheetStateSchema } from "../packages/contracts/src/systems/individualidades/index.ts";

// Progression thresholds from Individualidades V1.0, §3.2.
const progression = [
  [0, 1, 2], [300, 2, 2], [1200, 3, 3], [3750, 4, 3], [8400, 5, 3], [18300, 6, 3],
  [38400, 7, 4], [80000, 8, 4], [162500, 9, 5], [325500, 10, 5], [660000, 11, 6], [1350000, 12, 6],
];
for (const [index, [minimum, level, proficiency]] of progression.entries()) {
  test(`CALC-122: XP boundary ${minimum} and its neighbours`, () => {
    assert.deepEqual(progressionFromExperience(minimum), { level, proficiency });
    assert.deepEqual(progressionFromExperience(minimum + 1), { level, proficiency });
    if (index > 0) {
      const previous = progression[index - 1];
      assert.deepEqual(progressionFromExperience(minimum - 1), { level: previous[1], proficiency: previous[2] });
    }
  });
}

test("CALC-122: invalid XP is rejected without coercion; maximum supported level is retained", () => {
  for (const value of [-1, 0.1, NaN, Infinity, -Infinity, Number.MAX_SAFE_INTEGER + 1, "300", null, undefined]) {
    assert.throws(() => progressionFromExperience(value), RangeError);
    assert.equal(individualidadesExperienceSchema.safeParse(value).success, false);
  }
  assert.deepEqual(progressionFromExperience(Number.MAX_SAFE_INTEGER), { level: 12, proficiency: 6 });
  assert.equal(individualidadesExperienceSchema.safeParse(Number.MAX_SAFE_INTEGER).success, true);
});

test("creation requires every current eligibility fact; admin/author do not substitute for a grant", () => {
  for (let bits = 0; bits < 64; bits += 1) {
    const flags = Array.from({ length: 6 }, (_, i) => Boolean(bits & (1 << i)));
    const [accountActive, canAccessApp, hasTemplateGrant, versionPublished, versionRetired, moduleSupported] = flags;
    const expected = bits === 47; // all required true except retired (bit 4)
    assert.equal(canCreateSheet({ accountActive, canAccessApp, hasTemplateGrant, versionPublished, versionRetired, moduleSupported }), expected);
  }
  assert.equal(canCreateSheet({ accountActive: true, canAccessApp: true, hasTemplateGrant: false, versionPublished: true, versionRetired: false, moduleSupported: true, isAdmin: true, isAuthor: true }), false);
});

test("sheet names preserve Unicode, casing and internal spaces while rejecting empty or excessive names", () => {
  for (const name of ["  Ágata — O Eco  ", "a".repeat(160), "Lucas  Medina"]) {
    assert.equal(normalizeSheetName(name), name.trim());
    assert.equal(sheetNameSchema.parse(name), name.trim());
  }
  for (const name of ["", " \t\n ", "a".repeat(161)]) {
    assert.throws(() => normalizeSheetName(name), RangeError);
    assert.equal(sheetNameSchema.safeParse(name).success, false);
  }
  assert.throws(() => normalizeSheetName(null), TypeError);
});

test("blank initializer conforms to the strict module contract and exact source edition", () => {
  const state = createIndividualidadesInitialSheet("  Personagem de teste  ");
  assert.deepEqual(individualidadesInitialSheetStateSchema.parse(state), state);
  assert.equal(state.characterName, "Personagem de teste");
  assert.equal(state.experience, 0);
  assert.deepEqual(Object.values(state.attributes), [1, 1, 1, 1, 1, 1, 1]);
  assert.equal(state.trainingPointsReceived, 25);
  assert.deepEqual(Object.values(state.choices), [null, null, null, null]);
  assert.equal(state.resources.health.current, null);
  assert.equal(state.resources.individuality.maximum, null);
  assert.equal(state.money, null);
  assert.equal(state.equipment.length, 0);
  assert.equal(state.talents.length, 0);
  assert.equal(state.techniques.length, 0);
  assert.equal(Object.hasOwn(state, "level"), false);
  assert.equal(Object.hasOwn(state, "proficiency"), false);
  const source = JSON.parse(readFileSync(new URL("../docs/sources/rq028-v10-changes.json", import.meta.url)));
  assert.equal(state.rulesetSourceHash, source.sha256);
  assert.equal(individualidadesRulesetSourceHash, source.sha256);
  const october = JSON.parse(readFileSync(new URL("../docs/sources/book-edition-2026-10-28.json", import.meta.url)));
  const v09 = JSON.parse(readFileSync(new URL("../docs/sources/rq027-v09-individualidades-catalog.json", import.meta.url)));
  for (const rulesetSourceHash of [october.sha256, v09.sha256]) {
    assert.equal(individualidadesInitialSheetStateSchema.safeParse({ ...state, rulesetSourceHash }).success, true);
  }
});

test("instances and resource groups have no shared mutable defaults", () => {
  const first = createIndividualidadesInitialSheet("Primeira");
  const second = createIndividualidadesInitialSheet("Segunda");
  first.attributes.strength = 8;
  first.choices.specializationId = "offensive";
  first.equipment.push({ name: "Synthetic item" });
  first.resources.health.temporary = 7;
  assert.equal(second.attributes.strength, 1);
  assert.equal(second.choices.specializationId, null);
  assert.deepEqual(second.equipment, []);
  assert.equal(second.resources.health.temporary, 0);
  assert.equal(first.resources.stamina.temporary, 0);
  assert.equal(second.characterName, "Segunda");
});

test("initial-state validator rejects forged mechanics, old schema/source and unvalidated content", () => {
  const initial = () => createIndividualidadesInitialSheet("Teste");
  const mutations = [
    s => { s.level = 12; },
    s => { s.schemaVersion = 2; },
    s => { s.rulesetSourceHash = "f43417074489ca753db471db6bac4d24d760376f524ed8ba5f65cd9acb199530"; },
    s => { s.attributes.strength = 5; },
    s => { s.attributes.unknown = 1; },
    s => { s.resources.individuality.maximum = 0; },
    s => { s.choices.specializationId = "Emissora"; },
    s => { s.choices.focusId = "Vanguarda"; },
    s => { s.base.qualities.push({ name: "Unvalidated quality" }); },
    s => { s.techniques.push({ privateLibraryId: "another-user" }); },
    s => { s.money = 500; },
    s => { s.trainingPointsReceived = 100; },
  ];
  for (const mutate of mutations) { const state = initial(); mutate(state); assert.equal(individualidadesInitialSheetStateSchema.safeParse(state).success, false); }
});

const command = { commandId: "5a4ec6c9-2d83-4b44-8040-00c06576d5f1", templateVersionId: "17e186b0-da61-4bca-90c5-84f25b852b08", name: "  Arquivo de teste  " };
test("creation command accepts only a normalized name and UUID identifiers", () => {
  assert.equal(createSheetCommandSchema.parse(command).name, "Arquivo de teste");
  for (const field of ["userId", "ownerId", "role", "systemId", "templateId", "data", "characterName", "state"]) {
    assert.equal(createSheetCommandSchema.safeParse({ ...command, [field]: "forged" }).success, false);
  }
  for (const field of ["commandId", "templateVersionId"]) assert.equal(createSheetCommandSchema.safeParse({ ...command, [field]: "not-a-uuid" }).success, false);
});

test("core creation result is generic and rejects RPG data and internal authority", () => {
  const result = { sheetId: command.commandId, templateId: command.commandId, templateVersionId: command.templateVersionId, name: "Teste", systemId: "future-system" };
  assert.equal(createSheetResultSchema.safeParse(result).success, true);
  for (const field of ["experience", "strength", "quirk", "ownerId", "serviceKey", "payload"]) {
    assert.equal(createSheetResultSchema.safeParse({ ...result, [field]: "forged" }).success, false);
  }
});
