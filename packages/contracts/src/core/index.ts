import { z } from "zod";

/** DTO de metadados, não contrato de dados de Sheet ou engine de RPG. */
export const rpgSystemDefinitionSchema = z.object({
  id: z.string(),
  name: z.string(),
}).strict();

export type RpgSystemDefinitionDto = z.infer<typeof rpgSystemDefinitionSchema>;
