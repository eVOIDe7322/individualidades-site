import type { RpgSystemDefinition } from "@individualidades/domain/core";
import { individualidadesSystemDefinition } from "@individualidades/domain/systems/individualidades";
import { individualidadesSystemDefinitionSchema } from "@individualidades/contracts/systems/individualidades";

// A composição conhece módulos compilados; o Core não os importa.
export const rpgSystems: readonly RpgSystemDefinition[] = Object.freeze([
  individualidadesSystemDefinitionSchema.parse(individualidadesSystemDefinition),
]);
