import { createIndividualidadesInitialSheet, individualidadesSystemDefinition, progressionFromExperience } from "@individualidades/domain/systems/individualidades";
import { createSheetCommandSchema, rpgSystemDefinitionSchema } from "@individualidades/contracts/core";
import { individualidadesInitialSheetStateSchema, individualidadesSystemDefinitionSchema } from "@individualidades/contracts/systems/individualidades";

// Fixture de teste sem dados/segredos. Não fica em supabase/functions nem é publicada.
const definition = individualidadesSystemDefinitionSchema.parse(individualidadesSystemDefinition);
const coreValid = rpgSystemDefinitionSchema.safeParse(definition).success;
const wrongSystemRejected = !individualidadesSystemDefinitionSchema.safeParse({
  id: "fixture-other", name: "Fixture",
}).success;
const rpgFieldRejected = !rpgSystemDefinitionSchema.safeParse({ ...definition, strength: 4 }).success;
const initialStateValid = individualidadesInitialSheetStateSchema.safeParse(createIndividualidadesInitialSheet("Fixture")).success;
const xpProgressionValid = progressionFromExperience(300).level === 2 && progressionFromExperience(299).level === 1;
const forgedOwnerRejected = !createSheetCommandSchema.safeParse({
  commandId: "5a4ec6c9-2d83-4b44-8040-00c06576d5f1", templateVersionId: "17e186b0-da61-4bca-90c5-84f25b852b08",
  name: "Fixture", ownerId: "forged",
}).success;
if (!coreValid || !wrongSystemRejected || !rpgFieldRejected || !initialStateValid || !xpProgressionValid || !forgedOwnerRejected) throw new Error("Import probe assertion failed");
console.log("RQ004_IMPORT_PROBE_PASS " + JSON.stringify({ definition, coreValid, wrongSystemRejected, rpgFieldRejected, initialStateValid, xpProgressionValid, forgedOwnerRejected }));

// Mantém o main worker ativo até o runner encerrar o container isolado.
// A rede é desativada e nenhuma porta é publicada.
Deno.serve(() => new Response("test fixture only"));
