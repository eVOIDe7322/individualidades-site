/** IDs from the official Individualidades catalog; never infer effects by title or prose. */
export const individualidadesImproveAttributeTrainingId = "fefd2c28-952c-49cb-a06e-161b588372b0";
const trainingIds = {
  improveAttribute: individualidadesImproveAttributeTrainingId,
  toughSkin: "88d51171-bfe5-4795-ab50-838c41eaa68c",
  staminaReserve: "76157bd9-e2f8-55e6-bca4-3cf7a1d8d773",
  exponentialVitality: "291a8d66-c333-4d92-ad90-3b459d32264d",
} as const;

export const individualidadesAttributes = ["strength", "speed", "intelligence", "charisma", "constitution", "technique", "power"] as const;
export type IndividualidadesAttribute = typeof individualidadesAttributes[number];

type TrainingRecord = { id: string; attribute_increase?: IndividualidadesAttribute | null | undefined };
type ContentBinding = {
  instance_id: string;
  content_type: string;
  catalog_item_id?: string | null | undefined;
};

function officialTrainingIds(trainings: readonly TrainingRecord[], content: readonly ContentBinding[]) {
  const trainingIdsOnSheet = new Set(trainings.map(training => training.id));
  return new Map(content
    .filter(binding => binding.content_type === "training" && trainingIdsOnSheet.has(binding.instance_id) && binding.catalog_item_id)
    .map(binding => [binding.instance_id, binding.catalog_item_id!]));
}

/** Sums selected permanent attribute increases from official training purchases. */
export function individualidadesTrainingAttributeBonuses(
  trainings: readonly TrainingRecord[],
  content: readonly ContentBinding[],
): Record<IndividualidadesAttribute, number> {
  const bonus = Object.fromEntries(individualidadesAttributes.map(attribute => [attribute, 0])) as Record<IndividualidadesAttribute, number>;
  const officialItems = officialTrainingIds(trainings, content);
  for (const training of trainings) {
    if (officialItems.get(training.id) === trainingIds.improveAttribute && training.attribute_increase) {
      bonus[training.attribute_increase] += 1;
    }
  }
  return bonus;
}

/** Returns current official training bonuses that contribute to maximum Health. */
export function individualidadesTrainingHealthBonus(
  trainings: readonly TrainingRecord[],
  content: readonly ContentBinding[],
  constitution: number,
  level: number,
): number {
  const activeCatalogIds = new Set(officialTrainingIds(trainings, content).values());

  return (activeCatalogIds.has(trainingIds.toughSkin) ? constitution * 2 : 0)
    + (activeCatalogIds.has(trainingIds.exponentialVitality) ? level * 3 : 0);
}

/** Each official Reserve purchase contributes 2 PE, up to four purchases. */
export function individualidadesTrainingStaminaBonus(
  trainings: readonly TrainingRecord[],
  content: readonly ContentBinding[],
): number {
  const purchases = [...officialTrainingIds(trainings, content).values()]
    .filter(id => id === trainingIds.staminaReserve).length;
  return 2 * Math.min(4, purchases);
}
