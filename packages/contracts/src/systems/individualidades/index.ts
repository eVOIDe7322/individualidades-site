import { z } from "zod";
import { rpgSystemDefinitionSchema } from "../../core/index.ts";

export const individualidadesSystemDefinitionSchema = rpgSystemDefinitionSchema.extend({
  id: z.literal("individualidades"),
});
