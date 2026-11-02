import { findTechniqueArchetype } from "./technique-archetypes.ts";

export interface TechniquePiCommitmentInput {
  archetype: string | null;
  payment_kind: string | null;
  passive_mode: string | null;
  reserve_active: boolean;
  basic_cost: number | null;
}

/** Separates explicitly reserved techniques from automatic passive reserves. */
export function summarizeTechniquePiCommitments(techniques: readonly TechniquePiCommitmentInput[]) {
  let reserved = 0;
  let passive = 0;
  let reservedPending = false;
  let passivePending = false;
  let activeReservedCount = 0;
  let passiveReserveCount = 0;

  for (const technique of techniques) {
    const isPassive = findTechniqueArchetype(technique.archetype)?.id === "passiva";
    const isPassiveReserve = isPassive
      && technique.passive_mode === "reserve";
    const isActiveReserve = !isPassive
      && technique.payment_kind === "reserve"
      && technique.reserve_active;

    if (!isPassiveReserve && !isActiveReserve) continue;
    if (isPassiveReserve) passiveReserveCount += 1;
    else activeReservedCount += 1;

    if (technique.basic_cost === null || !Number.isSafeInteger(technique.basic_cost) || technique.basic_cost < 0) {
      if (isPassiveReserve) passivePending = true;
      else reservedPending = true;
      continue;
    }
    if (isPassiveReserve) passive += technique.basic_cost;
    else reserved += technique.basic_cost;
  }

  return {
    reserved: reservedPending ? null : reserved,
    passive: passivePending ? null : passive,
    activeReservedCount,
    passiveReserveCount,
  } as const;
}
