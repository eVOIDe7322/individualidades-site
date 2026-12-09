export const descriptionVariables = ["FOR", "VEL", "INT", "CAR", "CON", "TEC", "POD", "PROF", "NVL", "XP", "AUTO"] as const;
type BaseDescriptionVariable = "FOR" | "VEL" | "INT" | "CAR" | "CON" | "TEC" | "POD" | "PROF" | "NVL";
export type DescriptionVariables = Record<BaseDescriptionVariable, number> & Partial<Record<"XP" | "AUTO", number>>;

/** Bounded arithmetic only. No JavaScript, property access, calls or effect execution. */
export function calculateDescription(expression: string, values: DescriptionVariables, rounding: "floor" | "none" = "floor"): { result: number; expanded: string } | null {
  if (!expression.trim() || expression.length > 256) return null;
  const tokens: { text: string; value?: number }[] = [];
  let expanded = "";
  const matcher = /\s+|(?:\d+(?:[.,]\d+)?|[.,]\d+)|[A-Za-z_][A-Za-z_0-9]*|[+\-−*/×÷()]/gy;
  let offset = 0;
  while (offset < expression.length) {
    matcher.lastIndex = offset;
    const match = matcher.exec(expression);
    if (!match) return null;
    const text = match[0];
    offset = matcher.lastIndex;
    if (/^\s+$/.test(text)) { expanded += text; continue; }
    let value: number | undefined;
    if (/^[\d.,]/.test(text)) value = Number(text.replace(",", "."));
    else if (/^[A-Za-z_]/.test(text)) {
      if (!descriptionVariables.includes(text as typeof descriptionVariables[number])) return null;
      value = values[text as keyof DescriptionVariables];
    }
    if (value !== undefined && (!Number.isFinite(value) || Math.abs(value) > 1e12)) return null;
    if (/^[A-Za-z_]/.test(text) && value === undefined) return null;
    expanded += /^[A-Za-z_]/.test(text) ? `${text}(${value})` : text;
    tokens.push({ text: text === "×" ? "*" : text === "÷" ? "/" : text === "−" ? "-" : text, ...(value === undefined ? {} : { value }) });
    if (tokens.length > 128) return null;
  }
  let position = 0;
  const peek = () => tokens[position]?.text;
  const checked = (value: number) => {
    if (!Number.isFinite(value) || Math.abs(value) > 1e12) throw new Error("Calculation outside limits");
    return value;
  };
  function primary(depth: number): number {
    if (depth > 32) throw new Error("Expression too deep");
    const token = tokens[position++];
    if (!token) throw new Error("Missing operand");
    if (token.value !== undefined) return token.value;
    if (token.text === "+") return primary(depth + 1);
    if (token.text === "-") return -primary(depth + 1);
    if (token.text === "(") {
      const value = sum(depth + 1);
      if (tokens[position++]?.text !== ")") throw new Error("Missing closing parenthesis");
      return value;
    }
    throw new Error("Invalid operand");
  }
  function product(depth: number): number {
    let value = primary(depth);
    while (peek() === "*" || peek() === "/") {
      const operator = tokens[position++]!.text;
      const right = primary(depth);
      value = checked(operator === "*" ? value * right : value / right);
    }
    return value;
  }
  function sum(depth: number): number {
    let value = product(depth);
    while (peek() === "+" || peek() === "-") {
      const operator = tokens[position++]!.text;
      const right = product(depth);
      value = checked(operator === "+" ? value + right : value - right);
    }
    return value;
  }
  try {
    const value = sum(0);
    if (position !== tokens.length) return null;
    const exact = checked(value);
    const result = rounding === "floor" ? Math.floor(exact) : exact;
    return { result: Object.is(result, -0) ? 0 : result, expanded };
  } catch { return null; }
}

/** A sheet-owned formula replaces one numeric output while exposing its default as AUTO. */
export function applyCalculationFormula(formula: string | undefined, automatic: number | null, values: DescriptionVariables, rounding: "floor" | "none" = "floor"): { value: number | null; expanded: string | null; invalid: boolean } {
  if (!formula) return { value: automatic, expanded: null, invalid: false };
  if (automatic === null || !Number.isFinite(automatic)) return { value: null, expanded: null, invalid: true };
  const match = /^\{([^{}]{1,256})\}$/.exec(formula.trim());
  if (!match) return { value: null, expanded: null, invalid: true };
  const calculated = calculateDescription(match[1]!, { ...values, AUTO: automatic }, rounding);
  return calculated ? { value: calculated.result, expanded: calculated.expanded, invalid: false } : { value: null, expanded: null, invalid: true };
}
