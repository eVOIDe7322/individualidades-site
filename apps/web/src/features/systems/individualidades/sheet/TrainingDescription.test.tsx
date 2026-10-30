import {afterEach,describe,expect,it} from "vitest";
import {cleanup,render,screen} from "@testing-library/react";
import {individualidadesContentSnapshotSchema} from "@individualidades/contracts/systems/individualidades";
import {DescriptionValues} from "./DescriptionText";
import {TrainingDescription} from "./TrainingDescription";

afterEach(cleanup);
const snapshot=individualidadesContentSnapshotSchema.parse({instance_id:crypto.randomUUID(),content_type:"training",origin:"CUSTOM",version:1,definition:{name:"Treino privado",description:"Receba {5 * NVL} PV e {CON} minutos.",category:"Treinamento",repeatable:false,minimum_level:1,specialization:null,focus:null,weight:null,cost:10,requirements:"",reference:"Mesa",details:{}}});
describe("Training description",()=>{
 it("resolves only the matching instance snapshot and recomputes with current Sheet values",()=>{
  const renderAt=(level:number)=><DescriptionValues value={{FOR:2,VEL:3,INT:3,CAR:3,CON:4,TEC:3,POD:3,PROF:2,NVL:level}}><TrainingDescription instanceId={snapshot.instance_id} content={[snapshot]} /></DescriptionValues>;
  const {rerender}=render(renderAt(1));expect(screen.getByText("5 * NVL(1) = 5")).toBeInTheDocument();
  expect(screen.getByText("CON(4) = 4")).toBeInTheDocument();
  rerender(renderAt(3));expect(screen.getByText("5 * NVL(3) = 15")).toBeInTheDocument();
 });
 it("does not infer a legacy training definition or use a different instance",()=>{
  const {container}=render(<TrainingDescription instanceId={crypto.randomUUID()} content={[snapshot]} />);expect(container).toBeEmptyDOMElement();
 });
});
