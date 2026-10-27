import { describe, expect, it } from "vitest";
import { rpgSystemDefinitionSchema } from "@individualidades/contracts/core";
import { individualidadesSystemDefinitionSchema } from "@individualidades/contracts/systems/individualidades";
import { rpgSystems } from "./rpg-system-registry";

describe("compiled system composition", () => {
  it("registers only the first official module with valid Core metadata", () => {
    expect(rpgSystems).toEqual([{ id: "individualidades", name: "Individualidades" }]);
    expect(rpgSystems.every((value) => rpgSystemDefinitionSchema.safeParse(value).success)).toBe(true);
  });

  it("does not accept a different system through the Individualidades contract", () => {
    expect(individualidadesSystemDefinitionSchema.safeParse({
      id: "fixture-other-system", name: "Fixture",
    }).success).toBe(false);
  });

  it("rejects RPG fields in the Core metadata DTO", () => {
    expect(rpgSystemDefinitionSchema.safeParse({
      id: "individualidades", name: "Individualidades", strength: 4,
    }).success).toBe(false);
  });
});
