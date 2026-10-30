/** Generic file name, independent from the entity represented by an RPG. */
export const maxSheetNameLength = 160;

export function normalizeSheetName(value: string): string {
  if (typeof value !== "string") throw new TypeError("Invalid sheet name");
  const name = value.trim();
  if (name.length === 0 || name.length > maxSheetNameLength) {
    throw new RangeError("Invalid sheet name length");
  }
  return name;
}

/** Facts resolved by a trusted server; this function does not authenticate them. */
export interface SheetCreationEligibility {
  readonly accountActive: boolean;
  readonly canAccessApp: boolean;
  readonly hasTemplateGrant: boolean;
  readonly versionPublished: boolean;
  readonly versionRetired: boolean;
  readonly moduleSupported: boolean;
}

export function canCreateSheet(facts: SheetCreationEligibility): boolean {
  return facts.accountActive === true
    && facts.canAccessApp === true
    && facts.hasTemplateGrant === true
    && facts.versionPublished === true
    && facts.versionRetired === false
    && facts.moduleSupported === true;
}
