import { describe, expect, it } from "vitest";
import { individualidadesOfficialAbilitySchema } from "@individualidades/contracts/systems/individualidades";
import { resolvedBasicAbilities } from "./resolvedBasicAbilities";

const item = individualidadesOfficialAbilitySchema.parse({ id: "10000000-0000-4000-8000-000000000001", system_id: "individualidades", content_type: "basic_ability", origin: "OFFICIAL", version: 2, definition: { name: "Nome publicado", description: "Descrição publicada", category: "Habilidade básica", repeatable: false, minimum_level: 1, specialization: "ofensiva", focus: null, weight: null, cost: null, requirements: "", reference: "", details: { activation: "Passiva" } } });
describe("Current official basics",()=>{
  it("renders published definitions instead of compiled summaries",()=>{
    expect(resolvedBasicAbilities("ofensiva",[item])).toEqual([{name:"Nome publicado",description:"Descrição publicada",level:1,requirements:"",details:{activation:"Passiva"}}]);
  });
  it("keeps the legacy six basics when old API data lacks that specialization",()=>{
    const abilities=resolvedBasicAbilities("suporte",[item]);expect(abilities).toHaveLength(6);
    expect(abilities[0]?.name).toBe("Fundamentos de Suporte");expect(abilities.map(a=>a.level)).toEqual([1,3,5,7,9,12]);
  });
});
