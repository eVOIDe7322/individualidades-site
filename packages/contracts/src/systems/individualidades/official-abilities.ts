import { z } from "zod";
import { individualidadesContentDefinitionSchema } from "./catalog.ts";

export const individualidadesOfficialAbilitySchema = z.object({
  id: z.string().uuid(), system_id: z.literal("individualidades"),
  content_type: z.enum(["basic_ability", "ability"]), origin: z.literal("OFFICIAL"),
  version: z.number().int().positive(), definition: individualidadesContentDefinitionSchema,
}).strict();
export const individualidadesOfficialAbilityPublishSchema = z.object({
  content_id: z.string().uuid(), expected_version: z.number().int().positive(), command_id: z.string().uuid(),
  definition: individualidadesContentDefinitionSchema,
}).strict();
export type IndividualidadesOfficialAbility = z.infer<typeof individualidadesOfficialAbilitySchema>;
