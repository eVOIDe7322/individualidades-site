import { individualidadesSystemDefinition } from "@individualidades/domain/systems/individualidades";
import { rpgSystemDefinitionSchema } from "@individualidades/contracts/core";
import { individualidadesSystemDefinitionSchema } from "@individualidades/contracts/systems/individualidades";

// Fixture de teste sem dados/segredos. Não fica em supabase/functions nem é publicada.
const definition = individualidadesSystemDefinitionSchema.parse(individualidadesSystemDefinition);
const coreValid = rpgSystemDefinitionSchema.safeParse(definition).success;
const wrongSystemRejected = !individualidadesSystemDefinitionSchema.safeParse({
  id: "fixture-other", name: "Fixture",
}).success;
const rpgFieldRejected = !rpgSystemDefinitionSchema.safeParse({ ...definition, strength: 4 }).success;
if (!coreValid || !wrongSystemRejected || !rpgFieldRejected) throw new Error("Import probe assertion failed");
console.log("RQ004_IMPORT_PROBE_PASS " + JSON.stringify({ definition, coreValid, wrongSystemRejected, rpgFieldRejected }));

// Mantém o main worker ativo até o runner encerrar o container isolado.
// A rede é desativada e nenhuma porta é publicada.
Deno.serve(() => new Response("test fixture only"));
