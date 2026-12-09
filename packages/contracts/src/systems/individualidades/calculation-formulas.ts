import { z } from "zod";

const skillKeys = "acrobatics|athletics|performance|diplomacy|deception|dodge|fortitude|stealth|history|initiative|inspiration|intimidation|investigation|fight|medicine|perception|prediction|provocation|reflex|survival|tactics|technology|will";
export const individualidadesChoiceBonuses = ["passive_defense", "movement", "dodge", "block", "health", "stamina"] as const;
export type IndividualidadesChoiceBonus = typeof individualidadesChoiceBonuses[number];

const fixedKey = new RegExp(`^(attributes\\.(strength|speed|intelligence|charisma|constitution|technique|power)|progression\\.(level|proficiency|available_training_points)|resources\\.(health_max|stamina_max|individuality_reserved|individuality_passive|individuality_in_play)|combat\\.(passive_defense|movement|dodge|block|attack_base|dc_base|attack|dc)|bonuses\\.(${individualidadesChoiceBonuses.join("|")})|skills\\.(${skillKeys})\\.total)$`);
const techniqueKey = /^technique:[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}:(spaces\.(total|used|discount|additional|free)|range|area\.(radius|line|cone)|mode\.(basic|potent|extreme)\.(value|faces|pi))$/i;

export const calculationFormulaSchema = z.object({
  key: z.string().max(120).refine(key => fixedKey.test(key) || techniqueKey.test(key), "Cálculo não registrado."),
  formula: z.string().max(260).regex(/^\{[^{}]{1,256}\}$/, "Use uma expressão entre chaves, por exemplo {AUTO + 2}."),
}).strict();

export const individualidadesCalculationFormulasSchema = z.array(calculationFormulaSchema).max(400).superRefine((items, context) => {
  if (new Set(items.map(item => item.key)).size !== items.length) context.addIssue({ code: "custom", message: "Cada cálculo só pode ter uma fórmula." });
});

export type IndividualidadesCalculationFormula = z.infer<typeof calculationFormulaSchema>;
