import assert from "node:assert/strict";
import test from "node:test";
import { individualidadesSkills, skillTotal, resourceMaximums } from "../packages/domain/src/systems/individualidades/index.ts";
import { individualidadesSheetChangeSchema } from "../packages/contracts/src/systems/individualidades/index.ts";

test("all 23 source skills are unique and refer to an attribute", () => {
  assert.equal(individualidadesSkills.length,23); assert.equal(new Set(individualidadesSkills.map(s=>s[0])).size,23);
  assert.equal(individualidadesSkills.find(s=>s[1]==="Vontade")[2],"power");
});
test("training adds proficiency exactly once and manual bonuses remain signed", () => {
  assert.equal(skillTotal(4,false,2,-1),3); assert.equal(skillTotal(4,true,2,-1),5);
  assert.equal(skillTotal(-1,true,2,-3),-2);
});
test("odd resource inputs round only the final expression down", () => {
  assert.deepEqual(resourceMaximums(1,1,1,1,0,0),{health:15,stamina:2});
  assert.deepEqual(resourceMaximums(5,1,1,3,0,0),{health:26,stamina:4});
  assert.deepEqual(resourceMaximums(5,3,1,3,0,0),{health:34,stamina:5});
  assert.equal(resourceMaximums(3,1,1,2,-1,0).health,18);
});
test("editing commands reject authority, derived values, strings and unknown skill IDs", () => {
  for(const data of [{values:{owner_id:"fake"}},{values:{level:12}},{values:{experience:"300"}},{values:{experience:-1}},{values:{}},{skill:{id:"fake",trained:true,others:0}}]) assert.equal(individualidadesSheetChangeSchema.safeParse(data).success,false);
  assert.equal(individualidadesSheetChangeSchema.safeParse({skill:{id:"acrobatics",trained:true,others:-2}}).success,true);
});
