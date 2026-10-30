import type { IndividualidadesOfficialAbility } from "@individualidades/contracts/systems/individualidades";
import { basicAbilities } from "./basicAbilities";
import type { CombatSpecialization } from "./combatChoices";

export function resolvedBasicAbilities(specialization: CombatSpecialization, official: IndividualidadesOfficialAbility[]): { name: string; description: string; level: number; requirements: string; details: Record<string,string | undefined> }[] {
  const current = official.filter(item => item.content_type === "basic_ability" && item.definition.specialization === specialization);
  if (current.length) return current.sort((a,b)=>a.definition.minimum_level-b.definition.minimum_level).map(item => ({ name: item.definition.name, description: item.definition.description, level: item.definition.minimum_level, requirements: item.definition.requirements, details: item.definition.details }));
  return basicAbilities[specialization].map(ability => ({ ...ability, requirements: "", details: {} }));
}
