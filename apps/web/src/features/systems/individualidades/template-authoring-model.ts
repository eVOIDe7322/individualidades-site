import { individualidadesEditableSheetSchema, individualidadesTemplateDefinitionSchema, type IndividualidadesTemplateDefinition, type IndividualidadesCatalogItem, type IndividualidadesOfficialAbility, type IndividualidadesSheetChange } from "@individualidades/contracts/systems/individualidades";
import { createIndividualidadesTemplatePreview } from "./sheet";

const collections = { chosen_abilities: "chosenAbilities", training_entries: "trainingEntries", damage_defenses: "damageDefenses", equipment: "equipment", techniques: "techniques", qualities: "qualities", defects: "defects", talents: "talents" } as const;

export function templatePreview(definition: IndividualidadesTemplateDefinition, catalog: IndividualidadesCatalogItem[], basicAbilities: IndividualidadesOfficialAbility[]) {
  const base = createIndividualidadesTemplatePreview();
  const content = definition.officialContent.map(ref => {
    const item = catalog.find(item => item.id === ref.catalogItemId && item.content_type === ref.contentType && item.origin === "OFFICIAL");
    if (!item) throw new Error("Uma referência oficial está indisponível.");
    return { instance_id: ref.instanceId, content_type: ref.contentType, catalog_item_id: item.id, origin: "OFFICIAL" as const, version: item.version, definition: item.definition };
  });
  const values = { ...base.values, ...definition.values };
  for (const item of content) if (item.content_type === "variant" || item.content_type === "personality") values[item.content_type] = item.definition.name;
  const state = individualidadesEditableSheetSchema.parse({ ...base, values, content, basic_abilities: basicAbilities,
    skills: base.skills.map(skill => definition.skills.find(item => item.id === skill.id) ?? skill),
    qualities: definition.qualities, defects: definition.defects, damage_defenses: definition.damageDefenses,
    equipment: definition.equipment, techniques: definition.techniques, training_entries: definition.trainingEntries,
    talents: definition.talents.map(record => ({ ...record, remaining_uses: null })), chosen_abilities: definition.chosenAbilities.map(record => ({ ...record, remaining_uses: null })),
  });
  for (const item of content) {
    const collection = item.content_type === "talent" ? state.talents : item.content_type === "ability" ? state.chosen_abilities : item.content_type === "equipment" ? state.equipment : item.content_type === "training" ? state.training_entries : null;
    const record = collection?.find(record => record.id === item.instance_id);
    if (record) { record.name = item.definition.name; if ("description" in record) { record.description = item.definition.description; record.source = item.definition.reference; } }
  }
  state.techniques = state.techniques.map(record => ({ ...record, construction: record.construction ? { ...record.construction, modifications: record.construction.modifications.map(mod => {
    const item = catalog.find(item => item.id === mod.catalog_id && item.content_type === "modification" && item.origin === "OFFICIAL");
    if (!item) throw new Error("Uma Modificação oficial está indisponível.");
    return { ...mod, name: item.definition.name, description: item.definition.description, cost: item.definition.cost ?? mod.cost, category: item.definition.category as typeof mod.category, version: item.version };
  }) } : null }));
  return state;
}

export function changeTemplate(definition: IndividualidadesTemplateDefinition, change: IndividualidadesSheetChange, catalog: IndividualidadesCatalogItem[]): IndividualidadesTemplateDefinition {
  const next = structuredClone(definition);
  if ("values" in change) Object.assign(next.values, change.values);
  else if ("skill" in change) next.skills = [...next.skills.filter(item => item.id !== change.skill.id), change.skill];
  else if ("catalog" in change) {
    const item = catalog.find(item => item.id === change.catalog.item_id && item.origin === "OFFICIAL");
    if (!item || !["variant", "personality", "talent", "ability", "equipment", "training"].includes(item.content_type)) throw new Error("Conteúdo indisponível.");
    const type = item.content_type as IndividualidadesTemplateDefinition["officialContent"][number]["contentType"];
    next.officialContent = next.officialContent.filter(ref => ref.instanceId !== change.catalog.instance_id && (!["variant", "personality"].includes(type) || ref.contentType !== type));
    const id = change.catalog.instance_id;
    const collection = type === "talent" ? "talents" : type === "ability" ? "chosenAbilities" : type === "training" ? "trainingEntries" : type === "equipment" ? "equipment" : null;
    if (collection) {
      const record = { id, name: item.definition.name, ...(type === "training" ? { category: item.definition.category, points: change.catalog.points, attribute_increase: change.catalog.attribute_increase ?? null } : type === "equipment" ? { quantity: item.definition.default_quantity, weight: item.definition.weight, status: item.definition.details["state"] ?? "", notes: "" } : { description: item.definition.description, source: item.definition.reference }) };
      Object.assign(next, { [collection]: [...next[collection].filter(item => item.id !== id), record] });
    }
    next.officialContent.push({ instanceId: id, catalogItemId: item.id, contentType: type });
  } else if ("collection" in change && change.collection !== "conditions") {
    const key = collections[change.collection];
    const id = "removeId" in change ? change.removeId : change.record.id;
    let record: Record<string, unknown> | null = "record" in change ? { ...change.record } : null;
    if (record) { const { remaining_uses: _uses, ...initial } = record; void _uses; record = initial; }
    Object.assign(next, { [key]: [...next[key].filter(item => item.id !== id), ...(record ? [record] : [])] });
    if (!record) next.officialContent = next.officialContent.filter(ref => ref.instanceId !== id);
  } else throw new Error("Este dado não faz parte do conteúdo inicial.");
  return individualidadesTemplateDefinitionSchema.parse(next);
}
