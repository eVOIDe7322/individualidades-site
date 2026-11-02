import { calculateDescription, type DescriptionVariables } from "./description-calculation.ts";

type Modification = { name: string; origin: string; cost: number; discount: number; quality_id: string | null; config: { precision: "attack" | "dc" | null; forms: readonly string[]; action: string; duration: string; target: string; effect: string } };
type Construction = { extras: readonly { spaces: number }[]; modifications: readonly Modification[] };
type Quality = { id: string; grade: string };
export function qualityDiscountLimit(grade: string): number {
  const q = /^Q([1-5])$/.exec(grade)?.[1];
  return q ? Math.ceil(Number(q) / 2) : 0;
}
export function modificationDiscount(m: Pick<Modification, "name" | "origin" | "cost" | "discount" | "quality_id">, qualities: readonly Quality[]): number {
  if (m.origin === "OFFICIAL" && ["Automática", "Ação Independente"].includes(m.name)) return 0;
  return Math.min(m.cost, m.discount, qualityDiscountLimit(qualities.find(q => q.id === m.quality_id)?.grade ?? ""));
}
export function techniqueSpaces(grade: string, construction: Construction | null, qualities: readonly Quality[]) {
  const base = /^G([1-5])$/.exec(grade)?.[1];
  const total = grade === "G0" ? 0 : base ? Number(base) + (construction?.extras.reduce((n, e) => n + e.spaces, 0) ?? 0) : null;
  const used = construction?.modifications.reduce((n, m) => n + m.cost - modificationDiscount(m, qualities), 0) ?? 0;
  return { total, used, free: total === null ? null : total - used };
}

/** Receives the existing calculated range; never derives a distance from an Archetype. */
export function techniqueRange(original: string | null, doubled: boolean, values: DescriptionVariables): { value: string; pending: string | null } {
  const raw = original ?? "";
  const calculated = raw.replace(/\{([^{}]*)\}/g, (whole, expression: string) => {
    const result = calculateDescription(expression, values);
    return result ? String(result.result) : whole;
  });
  if (!doubled) return { value: raw, pending: null };
  const meters = /^\s*(\d+(?:[.,]\d+)?)\s*(m|metros?)?\s*$/i.exec(calculated);
  const number = meters ? Number(meters[1]!.replace(",", ".")) : NaN;
  if (!Number.isFinite(number) || number < 0 || number > 1e12) return { value: calculated, pending: "Alcance ampliado: informe o alcance original em metros ou uma expressão válida; alcance textual precisa de ajuste manual." };
  return { value: `${number * 2} m`, pending: null };
}

/** The same pre-existing Individuality calculations, shared by its page and Techniques. */
export function individualityCombat(values: { attack_attribute: string | null; dc_attribute: string | null; attack_bonus: number; dc_bonus: number }, attributes: Readonly<Record<string, number>>, trained: boolean, proficiency: number) {
  const attackBase = values.attack_attribute ? attributes[values.attack_attribute]! + (trained ? proficiency : 0) : null;
  const dcBase = values.dc_attribute ? 10 + attributes[values.dc_attribute]! + proficiency : null;
  return { attackBase, dcBase, attack: attackBase === null ? null : attackBase + values.attack_bonus, dc: dcBase === null ? null : dcBase + values.dc_bonus };
}
export function techniqueReadout(record: { range: string | null; area: string | null; action: string | null; duration: string | null; targets: string | null; construction: Construction | null }, values: DescriptionVariables, combat: { attack: number | null; dc: number | null }) {
  const mods = record.construction?.modifications ?? [];
  const has = (name: string) => mods.find(m => m.origin === "OFFICIAL" && m.name === name);
  const range = techniqueRange(record.range, Boolean(has("Alcance ampliado")), values);
  const precision = has("Precisão")?.config.precision;
  const area = has("Área");
  const enlargedArea = has("Grande área")?.config.effect;
  const duration = mods.find(m => m.config.duration)?.config.duration || record.duration;
  const action = has("Automática") ? "Sem ação" : has("Reação") ? `Reação${record.action ? ` ou ${record.action}` : ""}` : has("Ação Bônus") ? `Bônus${record.action ? ` ou ${record.action}` : ""}` : record.action;
  return { range: range.value, pending: range.pending, area: area ? [area.config.forms.join(" / "), enlargedArea || record.area].filter(Boolean).join(" · ") : enlargedArea || record.area,
    action, duration, targets: mods.find(m => m.config.target)?.config.target || record.targets,
    attack: combat.attack === null ? null : combat.attack + (precision === "attack" ? 2 : 0),
    dc: combat.dc === null ? null : combat.dc + (precision === "dc" ? 1 : 0) };
}
