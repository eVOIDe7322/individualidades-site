import { afterEach, beforeAll, beforeEach, expect, it, vi } from "vitest";
import { cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { createTechniqueConfiguration, type IndividualidadesCatalogItem, type IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import { TechniqueDialog } from "./TechniqueDialog";
import { DescriptionValues } from "./DescriptionText";
const api = vi.hoisted(() => ({ rpc: vi.fn() }));
vi.mock("../../../authentication", () => ({ getSupabaseClient: () => api }));
const definition = (name: string, cost: number) => ({ name, repeatable: false, default_quantity: 1, description: "Regra completa desta opção.", category: cost === 1 ? "Menor" : "Maior", requirements: "", reference: "Livro", minimum_level: 1, specialization: null, focus: null, weight: null, cost, details: {} });
const items: IndividualidadesCatalogItem[] = ["Alcance ampliado", "Área", "Precisão"].map((name,i) => ({ id: crypto.randomUUID(), system_id: "individualidades", content_type: "modification", origin: "OFFICIAL", version: 1, definition: definition(name,i === 1 ? 2 : 1) }));
items.push(...["Duração curta", "Duração significativa"].map((name,i): IndividualidadesCatalogItem => ({ id:crypto.randomUUID(),system_id:"individualidades",content_type:"modification",origin:"OFFICIAL",version:1,definition:definition(name,i+1) })));
const base = () => ({ id: crypto.randomUUID(), name: "Pulso", description: "Descrição preservada.", grade: "G3", action: "Padrão", range: "9 m", area: "Cone 6 m", targets: "Uma criatura", archetype: "Disparo", effect_attribute: "Poder", requirements: "Exige mãos livres", duration: "Instantânea", closure: "", payment: "Por uso", cost: 2, recharge: "Sem recarga", trigger: "", timing: "", resistance: "Reflexos", construction_review: "Notas anteriores", construction: null, configuration: null });
const actions = () => ({ onClose: vi.fn(), onSave: vi.fn().mockResolvedValue(true), onRetry: vi.fn().mockResolvedValue(true) });
let client: QueryClient;
function mount(record:IndividualidadesEditableSheet["techniques"][number]|undefined=base()) { const callbacks = actions(); client = new QueryClient({ defaultOptions: { queries: { retry: false, gcTime: 0 } } }); const state={qualities:[],content:[],training_entries:[],values:{strength:3,speed:3,intelligence:3,charisma:3,constitution:3,technique:3,power:3,experience:0,bonus_health:0,bonus_stamina:0,bonus_movement:0}} as unknown as IndividualidadesEditableSheet; render(<QueryClientProvider client={client}><DescriptionValues value={{ FOR:3,VEL:3,INT:3,CAR:3,CON:3,TEC:3,POD:3,PROF:2,NVL:3 }}><TechniqueDialog record={record} state={state} sheetId="sheet" userId="user" combat={{attack:6,dc:18}} busy={false} {...callbacks} /></DescriptionValues></QueryClientProvider>); return callbacks; }
beforeAll(() => { Object.defineProperty(HTMLDialogElement.prototype,"showModal",{configurable:true,value(this:HTMLDialogElement){this.open=true;}});Object.defineProperty(HTMLDialogElement.prototype,"close",{configurable:true,value(this:HTMLDialogElement){this.open=false;}}); });
beforeEach(() => { api.rpc.mockImplementation(async (name: string, request?: { definition: IndividualidadesCatalogItem["definition"]; command_id: string }) => name === "read_individualidades_catalog" ? {data:items,error:null} : {data:{id:request!.command_id,system_id:"individualidades",content_type:"modification",origin:"CUSTOM",version:1,definition:request!.definition},error:null}); });
afterEach(() => { cleanup(); client?.clear(); vi.clearAllMocks(); });
async function open() { fireEvent.click(screen.getByRole("button",{name:"＋ Adicionar modificação"})); await screen.findByRole("button",{name:/^Afetar uma área2 Espaços/}); }
it("offers G0 as the Instinctive Manifestation, without Spaces, and preserves normal PI cost", async () => {
  const a = mount();
  const grade = screen.getByRole("combobox", {name:"Grau *"});
  expect(within(grade).getByRole("option", {name:"G0 — Manifestação Instintiva"})).toHaveValue("G0");
  fireEvent.change(grade, {target:{value:"G0"}});
  expect(within(screen.getByRole("complementary")).getAllByText("0", {selector:"dd"})).toHaveLength(6);
  expect(screen.getByRole("button", {name:"＋ Adicionar modificação"})).toBeDisabled();
  expect(screen.getByText("Manifestação Instintiva · 0 PT · sem Espaços-base.")).toBeVisible();
  fireEvent.click(screen.getByRole("button", {name:"Salvar Técnica"}));
  await waitFor(() => expect(a.onSave).toHaveBeenCalledOnce());
  expect(a.onSave.mock.calls[0]![0].record).toMatchObject({grade:"G0", construction:null, cost:2, range:"9 m", description:"Descrição preservada."});
});
it("retains modifications when changing to G0 and back instead of silently removing the draft", async () => {
  mount(); await open();
  fireEvent.click(screen.getByRole("button", {name:/^Aumentar alcance1 Espaço/}));
  fireEvent.click(screen.getByRole("button", {name:"Voltar à Técnica"}));
  fireEvent.change(screen.getByRole("combobox", {name:"Grau *"}), {target:{value:"G0"}});
  expect(screen.getByRole("button", {name:"Aumentar alcance"})).toBeVisible();
  expect(screen.getByRole("button", {name:"Salvar Técnica"})).toBeDisabled();
  fireEvent.change(screen.getByRole("combobox", {name:"Grau *"}), {target:{value:"G3"}});
  expect(within(screen.getByRole("complementary")).getByText("2", {selector:"dd"})).toBeVisible();
  expect(screen.getByRole("button", {name:"Salvar Técnica"})).toBeEnabled();
});
it("shows secondary intentions immediately and the complete catalog with original names", async () => {
  mount(); await open();
  expect(screen.getByRole("button", {name:/^Precisão e impacto/})).toBeVisible();
  expect(screen.getByText("5 do livro · 0 personalizadas")).toBeVisible();
  fireEvent.click(screen.getByRole("button", {name:"Lista completa"}));
  for (const item of items) expect(screen.getByRole("button", {name:new RegExp(`^${item.definition.name}\\d`)})).toBeVisible();
  expect(within(screen.getByRole("complementary")).getAllByText("0", {selector:"dd"})[0]).toBeVisible();
  fireEvent.change(screen.getByLabelText("Buscar Modificação"), {target:{value:"Precisão"}});
  expect(screen.getByRole("button", {name:/^Precisão1 Espaço/})).toBeVisible();
  expect(screen.queryByRole("button", {name:/^Área2 Espaços/})).not.toBeInTheDocument();
});
it("keeps official catalog entries visible even when they have no intention mapping", async () => {
  api.rpc.mockResolvedValueOnce({data:[...items,{...items[0]!,id:crypto.randomUUID(),definition:definition("Referência sem grupo",1)}],error:null});
  mount(); await open();
  expect(screen.getByRole("button", {name:/^Referência sem grupo1 Espaço/})).toBeVisible();
});
it("explains a modification on hover or keyboard focus without selecting it and dismisses with Escape", async () => {
  mount(); await open();
  const option = screen.getByRole("button", {name:/^Aumentar alcance1 Espaço/});
  fireEvent.mouseEnter(option);
  const card = screen.getByRole("tooltip");
  expect(card).toHaveTextContent("Regra completa desta opção.");
  expect(card).toHaveTextContent("Livro");
  expect(option).toHaveAttribute("aria-describedby", card.id);
  expect(within(screen.getByRole("complementary")).getAllByText("0", {selector:"dd"})[0]).toBeVisible();
  fireEvent.keyDown(option, {key:"Escape"});
  expect(screen.queryByRole("tooltip")).not.toBeInTheDocument();
  expect(screen.getByRole("heading", {name:"Adicionar Modificação"})).toBeVisible();
  fireEvent.focus(option);
  expect(screen.getByRole("tooltip")).toBeVisible();
  fireEvent.blur(option);
  expect(screen.queryByRole("tooltip")).not.toBeInTheDocument();
  fireEvent.mouseEnter(option);
  fireEvent.focus(screen.getByRole("button", {name:/^Afetar uma área2 Espaços/}));
  expect(screen.getAllByRole("tooltip")).toHaveLength(1);
  expect(screen.getByRole("tooltip")).toHaveTextContent("Afetar uma área");
});
it("shows details without selection and reveals only area controls after choosing", async () => { const a=mount();expect(screen.queryByText(/DE 4/)).not.toBeInTheDocument();await open();fireEvent.click(screen.getByRole("button",{name:"Ver detalhes de Afetar uma área"}));expect(within(screen.getByRole("complementary")).getAllByText("0",{selector:"dd"})[0]).toBeVisible();expect(screen.queryByText("FORMAS DE APLICAÇÃO")).not.toBeInTheDocument();fireEvent.click(screen.getByRole("button",{name:"Escolher Modificação"}));expect(screen.getByText("FORMAS DE APLICAÇÃO")).toBeVisible();expect(screen.queryByLabelText("Gatilho")).not.toBeInTheDocument();fireEvent.click(screen.getByRole("button",{name:"Raio"}));fireEvent.click(screen.getByRole("button",{name:"Cone"}));expect(screen.getByRole("button",{name:"✓ Raio"})).toHaveAttribute("aria-pressed","true");fireEvent.click(screen.getByRole("button",{name:"Voltar à Técnica"}));fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());const r=a.onSave.mock.calls[0]![0].record;expect(r).toMatchObject({name:"Pulso",range:"9 m",area:"Cone 6 m",targets:"Uma criatura",construction_review:"Notas anteriores",cost:2});expect(r.construction.modifications[0].config.forms).toEqual(["Raio","Cone"]);});
it("add/remove reach preserves every original field and never compounds the range",async()=>{const a=mount();await open();fireEvent.click(screen.getByRole("button",{name:/^Aumentar alcance1 Espaço/}));expect(screen.getAllByText("18 m").length).toBeGreaterThan(0);fireEvent.click(screen.getByRole("button",{name:"Voltar à Técnica"}));fireEvent.click(screen.getByRole("button",{name:"Remover Aumentar alcance"}));fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());expect(a.onSave.mock.calls[0]![0].record).toMatchObject({range:"9 m",area:"Cone 6 m",payment:"Por uso",cost:2,construction:{modifications:[]}});});
it("selects an existing private modification without offering creation inside the Technique editor",async()=>{const custom:IndividualidadesCatalogItem={...items[0]!,id:crypto.randomUUID(),origin:"CUSTOM",definition:definition("Eco da mesa",1)};api.rpc.mockResolvedValueOnce({data:[...items,custom],error:null});const a=mount();await open();expect(screen.queryByRole("button",{name:"＋ Criar Modificação personalizada"})).not.toBeInTheDocument();fireEvent.change(screen.getByLabelText("Buscar Modificação"),{target:{value:"Eco da mesa"}});fireEvent.click(screen.getByRole("button",{name:/^Eco da mesa1 Espaço/}));fireEvent.click(screen.getByRole("button",{name:"Voltar à Técnica"}));fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());const m=a.onSave.mock.calls[0]![0].record.construction.modifications[0];expect(m).toMatchObject({origin:"CUSTOM",catalog_id:null,cost:1,name:"Eco da mesa"});});
it("preserves the draft on a failed save and retries the existing command",async()=>{const a=mount();a.onSave.mockResolvedValue(false);fireEvent.change(screen.getByLabelText("Nome *"),{target:{value:"Rascunho preservado"}});fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await screen.findByRole("alert");expect(screen.getByLabelText("Nome *")).toHaveValue("Rascunho preservado");fireEvent.click(screen.getByRole("button",{name:"Tentar novamente"}));await waitFor(()=>expect(a.onClose).toHaveBeenCalledOnce());expect(a.onSave).toHaveBeenCalledOnce();expect(a.onRetry).toHaveBeenCalledOnce();});
it("opens concrete duration alternatives without adding a group or changing unrelated parameters",async()=>{const a=mount();await open();fireEvent.click(screen.getByRole("button",{name:"Ver detalhes de Adicionar duração"}));expect(screen.getAllByText("Regra completa desta opção.")).toHaveLength(2);expect(within(screen.getByRole("complementary")).getAllByText("0",{selector:"dd"})[0]).toBeVisible();fireEvent.click(screen.getByRole("button",{name:/^Adicionar duração1–2 Espaços/}));fireEvent.click(screen.getByRole("button",{name:/^Duração significativa2 Espaços/}));expect(screen.getByLabelText("Duração aplicada")).toHaveValue("3 rodadas");fireEvent.click(screen.getByRole("button",{name:"Voltar à Técnica"}));fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());expect(a.onSave.mock.calls[0]![0].record).toMatchObject({action:"Padrão",range:"9 m",area:"Cone 6 m",duration:"Instantânea",construction:{modifications:[{name:"Duração significativa",cost:2,config:{duration:"3 rodadas"}}]}});});

it("MD02 selects a book archetype and attribute, computes results, and persists its typed inputs",async()=>{
 const a=mount(); // Migrating a legacy record requires explicit selections.
 fireEvent.click(screen.getByRole("button",{name:/ARQUÉTIPO/}));
 expect(screen.getByRole("heading",{name:"Selecionar Arquétipo"})).toBeVisible();
 fireEvent.click(screen.getByRole("button",{name:/^CuraRecupera PV/}));
 expect(screen.queryByLabelText("Tipo de dano")).not.toBeInTheDocument();
 expect(screen.queryByLabelText("Ataque existente")).not.toBeInTheDocument();
 expect(screen.getByRole("combobox",{name:/Forma de alcance/})).toHaveValue("manual");
 fireEvent.change(screen.getByRole("combobox",{name:/Forma de alcance/}),{target:{value:"touch"}});
 fireEvent.change(screen.getByRole("combobox",{name:/Pagamento/}),{target:{value:"consumption"}});
 expect(screen.getByRole("table",{name:"Intensidades da Técnica"})).toHaveTextContent("2d6 PV curados");
 fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));
 await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());
 expect(a.onSave.mock.calls[0]![0].record.configuration).toMatchObject({version:1,application:"healing",range_mode:"touch",review_fields:[]});
});
it("MD02 area uses calculated dimensions and the existing DC; removing reach restores range",async()=>{
 const record={...base(),configuration:{...createTechniqueConfiguration(),application:"damage" as const,range_mode:"distance" as const,resolution:"attack" as const,target_kind:"creature" as const,duration_kind:"instant" as const,payment_kind:"consumption" as const,damage_type:"Fogo"}};
 mount(record); await open(); fireEvent.click(screen.getByRole("button",{name:/^Aumentar alcance1 Espaço/}));
 expect(screen.getAllByText("27 m").length).toBeGreaterThan(0);
 fireEvent.click(screen.getByRole("button",{name:"Voltar"}));fireEvent.click(screen.getByRole("button",{name:/^Afetar uma área2 Espaços/}));
 fireEvent.click(screen.getByRole("button",{name:"Raio"}));fireEvent.click(screen.getByRole("button",{name:"Cone"}));
 expect(screen.getAllByText("Raio 4 m / Cone 7 m").length).toBeGreaterThan(0);
 expect(screen.getByRole("complementary")).toHaveTextContent("Per\u00edcia \u00b7 CD 18");
 fireEvent.click(screen.getByRole("button",{name:"Voltar à Técnica"}));fireEvent.click(screen.getByRole("button",{name:"Remover Aumentar alcance"}));
 expect(screen.getAllByText("13 m").length).toBeGreaterThan(0);expect(screen.getByLabelText("Descrição narrativa")).toHaveValue("Descrição preservada.");
});
it("MD02 starts with explicit pending choices and reveals the thirteen book models",async()=>{
 const a=mount({...base(),archetype:"",effect_attribute:"",grade:"",configuration:createTechniqueConfiguration()});
 expect(screen.getByRole("heading",{name:"Selecione um Arquétipo"})).toBeVisible();
 fireEvent.click(screen.getByRole("button",{name:/ARQUÉTIPO/}));
 for(const label of [/^DisparoAtaque/,/^Golpe PotencializadoArma/,/^PassivaNatural/,/^BarreiraEstrutura/])expect(screen.getByRole("button",{name:label})).toBeVisible();
 fireEvent.click(screen.getByRole("button",{name:/^ReforçoRD/}));
 expect(screen.getByRole("combobox",{name:/Atributo do efeito/})).toHaveValue("");
 expect(screen.getByRole("table",{name:"Intensidades da Técnica"})).toHaveTextContent("Pendente");
 expect(a.onSave).not.toHaveBeenCalled();
});

it("keeps unsupported legacy attribute text until the user explicitly adopts references",async()=>{const a=mount({...base(),effect_attribute:"Da Base"});fireEvent.change(screen.getByLabelText("Nome *"),{target:{value:"Só renomeada"}});fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());expect(a.onSave.mock.calls[0]![0].record).toMatchObject({effect_attribute:"Da Base",configuration:null});});
it("natural Passive sets free payment, has no maintenance charge, and preserves a manual natural effect",async()=>{
 const a=mount({...base(),archetype:"Passiva",configuration:{...createTechniqueConfiguration(),application:"manual",range_mode:"personal",target_kind:"self",duration_kind:"sustained",payment_kind:"consumption"}});
 fireEvent.change(screen.getByRole("combobox",{name:"Funcionamento da Passiva"}),{target:{value:"natural"}});
 expect(screen.getByLabelText("Pagamento registrado")).toHaveValue("Livre");expect(screen.queryByLabelText("Intervalo de manutenção")).not.toBeInTheDocument();
 fireEvent.change(screen.getByLabelText("Resultado Básico"),{target:{value:"Olhos luminosos"}});fireEvent.change(screen.getByLabelText("Origem / justificativa"),{target:{value:"Expressão natural da Base"}});
 expect(screen.getByRole("table",{name:"Intensidades da Técnica"})).toHaveTextContent("0 PI");fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());expect(a.onSave.mock.calls[0]![0].record.cost).toBe(0);
});
it("keeps sustained ending independent from the Extreme consequence",async()=>{
 const a=mount({...base(),archetype:"Barreira",duration:"Sustentada",configuration:{...createTechniqueConfiguration(),application:"barrier",range_mode:"distance",target_kind:"position",duration_kind:"sustained",payment_kind:"consumption",maintenance_interval:"A cada rodada"}});
 fireEvent.change(screen.getByLabelText("Encerramento"),{target:{value:"Ao perder concentração"}});fireEvent.click(screen.getByText("Extrema e outros parâmetros"));fireEvent.change(screen.getByLabelText("Consequência Extrema"),{target:{value:"Enfraquecido após usar"}});
 expect(screen.getByLabelText("Encerramento")).toHaveValue("Ao perder concentração");fireEvent.click(screen.getByRole("button",{name:"Salvar Técnica"}));await waitFor(()=>expect(a.onSave).toHaveBeenCalledOnce());expect(a.onSave.mock.calls[0]![0].record).toMatchObject({closure:"Ao perder concentração",configuration:{extreme_consequence:"Enfraquecido após usar"}});
});
