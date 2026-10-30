/** CALC-122; source PDF supplied 2026-10-28, section 3.2, physical page 14. */
export const individualidadesXpProgression = Object.freeze([
  Object.freeze({ minimumExperience: 0, level: 1, proficiency: 2 }),
  Object.freeze({ minimumExperience: 300, level: 2, proficiency: 2 }),
  Object.freeze({ minimumExperience: 1200, level: 3, proficiency: 3 }),
  Object.freeze({ minimumExperience: 3750, level: 4, proficiency: 3 }),
  Object.freeze({ minimumExperience: 8400, level: 5, proficiency: 3 }),
  Object.freeze({ minimumExperience: 18300, level: 6, proficiency: 3 }),
  Object.freeze({ minimumExperience: 38400, level: 7, proficiency: 4 }),
  Object.freeze({ minimumExperience: 80000, level: 8, proficiency: 4 }),
  Object.freeze({ minimumExperience: 162500, level: 9, proficiency: 5 }),
  Object.freeze({ minimumExperience: 325500, level: 10, proficiency: 5 }),
  Object.freeze({ minimumExperience: 660000, level: 11, proficiency: 6 }),
  Object.freeze({ minimumExperience: 1350000, level: 12, proficiency: 6 }),
]);

export interface IndividualidadesProgression {
  readonly level: number;
  readonly proficiency: number;
}

export function progressionFromExperience(experience: number): IndividualidadesProgression {
  if (!Number.isSafeInteger(experience) || experience < 0) {
    throw new RangeError("Experience must be a non-negative safe integer");
  }
  for (let index = individualidadesXpProgression.length - 1; index >= 0; index -= 1) {
    const row = individualidadesXpProgression[index];
    if (row && experience >= row.minimumExperience) {
      return { level: row.level, proficiency: row.proficiency };
    }
  }
  throw new RangeError("Experience has no supported progression");
}
