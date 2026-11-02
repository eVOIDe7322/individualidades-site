import { z } from "zod";
import { sheetNameSchema } from "../../core/index.ts";

export const individualidadesContentTypeSchema = z.enum(["variant", "personality", "talent", "ability", "equipment", "condition", "training", "modification"]);
export const individualidadesContentDefinitionSchema = z.object({
  name: sheetNameSchema,
  repeatable: z.boolean(),
  default_quantity: z.number().int().min(0).max(2147483647).default(1),
  description: z.string().trim().min(1).max(20000),
  category: z.string().max(160),
  requirements: z.string().max(4000),
  reference: z.string().max(1000),
  minimum_level: z.number().int().min(1).max(12),
  specialization: z.enum(["ofensiva", "tatica", "suporte"]).nullable(),
  focus: z.enum(["vanguarda", "duelista", "artilheiro", "atirador", "escaramucador", "controlador", "guardiao", "amparador", "estrategista"]).nullable(),
  weight: z.number().min(0).max(1000000).nullable(),
  cost: z.number().int().min(0).max(2147483647).nullable(),
  details: z.object(Object.fromEntries(["activation", "frequency", "range", "duration", "resource", "resistance", "ending", "severity", "trait", "passives", "ability", "price", "state", "repetition"].map(key => [key, z.string().max(4000).optional()]))).strict(),
}).strict();
export const individualidadesCatalogItemSchema = z.object({
  id: z.string().uuid(), system_id: z.literal("individualidades"), content_type: individualidadesContentTypeSchema,
  origin: z.enum(["OFFICIAL", "CUSTOM"]), version: z.number().int().positive(), definition: individualidadesContentDefinitionSchema,
}).strict();
export const individualidadesContentSnapshotSchema = z.object({
  instance_id: z.string().uuid(), content_type: individualidadesContentTypeSchema,
  catalog_item_id: z.string().uuid().nullable().optional(),
  origin: z.enum(["OFFICIAL", "CUSTOM"]), version: z.number().int().positive(), definition: individualidadesContentDefinitionSchema,
}).strict();
export const individualidadesCatalogSelectionSchema = z.object({ catalog: z.object({
  item_id: z.string().uuid(), instance_id: z.string().uuid(), requirements_confirmed: z.boolean().optional(),
  attribute_increase: z.enum(["strength","speed","intelligence","charisma","constitution","technique","power"]).optional(),
  points: z.number().int().min(0).max(2147483647), source: z.string().max(1000), duration: z.string().max(1000),
}).strict() }).strict();
export type IndividualidadesContentType = z.infer<typeof individualidadesContentTypeSchema>;
export type IndividualidadesContentDefinition = z.infer<typeof individualidadesContentDefinitionSchema>;
export type IndividualidadesCatalogItem = z.infer<typeof individualidadesCatalogItemSchema>;
