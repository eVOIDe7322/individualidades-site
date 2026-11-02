/** Official training item: Expansão de Reserva (current Individualidades catalog). */
export const expansionOfReserveTrainingId = "cc3fe8ad-ac94-4680-a8d9-abc09ac250f0";

type TrainingRecord = { id: string };
type ContentBinding = {
  instance_id: string;
  content_type: string;
  catalog_item_id?: string | null | undefined;
};

/** The Base value is the entered PI maximum before bonuses from linked official trainings. */
export function individualidadesPiMaximum(
  baseMaximum: number | null,
  trainings: readonly TrainingRecord[],
  content: readonly ContentBinding[],
): number | null {
  if (baseMaximum === null) return null;

  const trainingIds = new Set(trainings.map(training => training.id));
  const expansions = content.filter(binding =>
    binding.content_type === "training"
    && binding.catalog_item_id === expansionOfReserveTrainingId
    && trainingIds.has(binding.instance_id),
  ).length;

  return baseMaximum + expansions * 2;
}
