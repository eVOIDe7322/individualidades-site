import { z } from "zod";

export const techniqueModificationConfigSchema = z.object({
  forms: z.array(z.enum(["Raio", "Linha", "Cone"])).max(2),
  precision: z.enum(["attack", "dc"]).nullable(),
  effect: z.string().max(4000),
  action: z.string().max(1000),
  trigger: z.string().max(1000),
  timing: z.string().max(1000),
  duration: z.string().max(1000),
  target: z.string().max(1000),
}).strict();
export const techniqueModificationSchema = z.object({
  id: z.string().uuid(), catalog_id: z.string().uuid().nullable(), origin: z.enum(["OFFICIAL", "CUSTOM"]),
  version: z.number().int().positive().max(2147483647), name: z.string().trim().min(1).max(160),
  description: z.string().min(1).max(20000), category: z.enum(["Menor", "Maior", "Excepcional"]),
  cost: z.number().int().min(1).max(3), quality_id: z.string().uuid().nullable(),
  discount: z.number().int().min(0).max(3), quality_reason: z.string().max(1000),
  config: techniqueModificationConfigSchema,
}).strict().refine(m => m.cost === ({ Menor: 1, Maior: 2, Excepcional: 3 })[m.category]
  && (m.origin === "OFFICIAL" ? m.catalog_id !== null : m.catalog_id === null)
  && m.discount <= m.cost && (!m.discount || Boolean(m.quality_id && m.quality_reason.trim()))
  && new Set(m.config.forms).size === m.config.forms.length, "Confira a classe, origem e o desconto.");
export const techniqueConstructionSchema = z.object({
  version: z.literal(1),
  extras: z.array(z.object({ kind: z.enum(["limitation", "improvement"]), source: z.string().trim().min(1).max(1000), spaces: z.number().int().min(1).max(1000), limitation_type: z.enum(["recarga", "preparacao", "imobilidade", "membro", "concentracao", "autodano", "pe", "pi", "ambiente", "pessoal", "alvo", "exposicao", "perda"]).optional() }).strict()
    .refine(e => (e.kind !== "limitation" || e.spaces <= 3) && (!e.limitation_type || e.kind === "limitation"))).max(32),
  modifications: z.array(techniqueModificationSchema).max(32),
}).strict().refine(c => new Set(c.modifications.map(m => m.id)).size === c.modifications.length
  && new Set(c.modifications.filter(m => m.catalog_id).map(m => m.catalog_id)).size === c.modifications.filter(m => m.catalog_id).length);
export type TechniqueModification = z.infer<typeof techniqueModificationSchema>;
export type TechniqueConstruction = z.infer<typeof techniqueConstructionSchema>;
