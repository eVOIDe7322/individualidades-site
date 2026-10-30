import {afterEach,describe,expect,it} from "vitest";
import {cleanup,render,screen} from "@testing-library/react";
import {AbilityDetails} from "./AbilityDetails";
import {DescriptionValues} from "./DescriptionText";
afterEach(cleanup);
describe("Structured ability and talent fields",()=>{
 it("renders existing form fields and formulas using the Sheet context",()=>{
  render(<DescriptionValues value={{FOR:2,VEL:3,INT:3,CAR:2,CON:3,TEC:3,POD:3,PROF:2,NVL:1}}><AbilityDetails definition={{requirements:"Carisma 5.",details:{activation:"Ação bônus.",frequency:"{PROF} por Descanso Longo.",range:"Até {6 + 0,5 * CAR} metros.",duration:"Até o fim do próximo turno.",resource:"Sem custo adicional.",resistance:"Vontade contra CD {10 + PROF + CAR}."}}} /></DescriptionValues>);
  for(const label of ['Requisitos:','Ativação:','Frequência / recuperação:','Alcance / alvos:','Duração:','Custo / recurso:','Resistência:'])expect(screen.getByText(label)).toBeVisible();
  expect(screen.getByText('PROF(2) = 2')).toBeInTheDocument();
  expect(screen.getByText('6 + 0,5 * CAR(2) = 7')).toBeInTheDocument();
  expect(screen.getByText('10 + PROF(2) + CAR(2) = 14')).toBeInTheDocument();
 });
 it("does not fabricate metadata when it was not provided",()=>{
  const {container}=render(<AbilityDetails definition={{requirements:"",details:{}}} />);expect(container).toBeEmptyDOMElement();
 });
});
