import { z } from "zod";

export const techniqueConfigurationSchema = z.object({
  version: z.literal(1),
  range_mode: z.enum(["distance", "body", "personal", "touch", "attack", "manual"]).nullable(),
  resolution: z.enum(["attack", "resistance", "none", "manual"]).nullable(),
  target_kind: z.enum(["self", "creature", "ally", "position", "area", "object", "manual"]).nullable(),
  duration_kind: z.enum(["instant", "lasting", "sustained", "concentrated", "permanent", "manual"]).nullable(),
  payment_kind: z.enum(["consumption", "reserve", "continuous", "manual"]).nullable(),
  application: z.enum(["damage", "barrier", "rd", "support", "movement", "control", "healing", "structure", "manual"]).nullable(),
  equivalent: z.enum(["disparo", "barreira", "reforco", "suporte", "mobilidade", "cura", "controle", "criacao"]).nullable(),
  passive_mode: z.enum(["natural", "reserve", "conditional", "reactive", "automatic"]).nullable(),
  /** User-controlled live state for non-passive techniques paid by PI reserve. */
  reserve_active: z.boolean().default(false),
  area_form: z.enum(["Raio", "Linha", "Cone"]).nullable(),
  damage_type: z.string().max(160),
  movement_mode: z.string().max(1000),
  benefit_test: z.string().max(1000),
  control_direction: z.enum(["push", "pull", "both", "manual"]).nullable(),
  reaction_count: z.number().int().min(1).max(3),
  frequency: z.string().max(1000),
  maintenance_interval: z.string().max(1000),
  attack_item_id: z.string().uuid().nullable(),
  attack_name: z.string().max(160),
  attack_damage: z.string().max(1000),
  attack_source: z.string().max(1000),
  cost_mode: z.enum(["standard", "manual"]),
  efficiency: z.number().int().min(0).max(32),
  efficiency_source: z.string().max(1000),
  manual_potent_cost: z.number().int().min(0).max(2147483647).nullable(),
  manual_extreme_cost: z.number().int().min(0).max(2147483647).nullable(),
  manual_result: z.string().max(4000),
  manual_potent_result: z.string().max(4000),
  manual_extreme_result: z.string().max(4000),
  manual_reason: z.string().max(1000),
  extreme_consequence: z.string().max(1000).default(""),
  review_fields: z.array(z.enum(["range_mode", "resolution", "target_kind", "duration_kind", "payment_kind", "application", "attack", "modifications"])).max(8),
}).strict().refine(c => (!c.efficiency || Boolean(c.efficiency_source.trim())) && new Set(c.review_fields).size === c.review_fields.length, "Registre a origem da Eficiência e revise as pendências.");
export type TechniqueConfiguration = z.infer<typeof techniqueConfigurationSchema>;

export function createTechniqueConfiguration(): TechniqueConfiguration {
  return { version:1, range_mode:null, resolution:null, target_kind:null, duration_kind:null, payment_kind:null,
    application:null, equivalent:null, passive_mode:null, reserve_active:false, area_form:null, damage_type:"", movement_mode:"", benefit_test:"", control_direction:null,
    reaction_count:1, frequency:"", maintenance_interval:"", attack_item_id:null, attack_name:"", attack_damage:"", attack_source:"",
    cost_mode:"standard", efficiency:0, efficiency_source:"", manual_potent_cost:null, manual_extreme_cost:null,
    manual_result:"", manual_potent_result:"", manual_extreme_result:"", manual_reason:"", extreme_consequence:"", review_fields:[] };
}
