// Fictional fixture definitions. Not actual ECU detection, vehicle data, or OEM capability.
import type {InspectionArchitecture} from "./inspection-matrix";
export type ModuleState="AVAILABLE"|"UNAVAILABLE"|"NOT_TESTED";
export type Reading={label:string;value:number;unit:string};
export type Fault={code:string;description:string;status:"CONFIRMED"|"PENDING"|"STORED";frame:Reading[]};
export type ModuleResult={id:string;name:string;state:ModuleState;reason:string;faults:Fault[]};
export type Scan={id:string;architecture:InspectionArchitecture;capturedAt:string;source:"SYNTHETIC_FIXTURE";modules:ModuleResult[]};
export type SavedFault={scanId:string;architecture:InspectionArchitecture;moduleId:string;moduleName:string;capturedAt:string;source:Scan["source"];fault:Fault;savedAt:string};
export const moduleStateLabel:Record<ModuleState,string>={AVAILABLE:"Sample read available",UNAVAILABLE:"Unavailable / unsupported",NOT_TESTED:"Not tested"};
const available=(id:string,name:string,faults:Fault[]=[]):ModuleResult=>({id,name,state:"AVAILABLE",reason:"Local fictional read fixture",faults});
const unavailable=(id:string,name:string,reason:string):ModuleResult=>({id,name,state:"UNAVAILABLE",reason,faults:[]});
const notTested=(id:string,name:string,reason:string):ModuleResult=>({id,name,state:"NOT_TESTED",reason,faults:[]});
const engine=()=>available("ecm","ECM · Engine",[{code:"P0300",description:"Sample multiple-cylinder misfire code",status:"CONFIRMED",frame:[{label:"Engine speed",value:850,unit:"rpm"},{label:"Coolant temperature",value:82,unit:"°C"}]}]);
const body=()=>available("bcm","BCM · Body control",[{code:"P0562",description:"Sample system-voltage code",status:"STORED",frame:[]}]);
export function discoverModules(era:InspectionArchitecture,protectedPreview=false):ModuleResult[]{
 if(era==="Mechanical")return [];
 if(era==="EFI")return [engine(),unavailable("tcm","TCM · Transmission","Sample legacy interface unsupported"),notTested("abs","ABS · Brake control","Equipment applicability not verified")];
 const common=[body(),available("abs","ABS · Brake control"),protectedPreview?available("srs","SRS · Restraints"):unavailable("srs","SRS · Restraints","Sample protected module; authorization not established"),notTested("eps","EPS · Steering","Equipment applicability not verified"),available("hvac","HVAC · Climate control"),notTested("adas","ADAS · Driver assistance","Equipment applicability not verified")];
 const drive=era==="BEV"?[available("evc","EVC · Electric drive")]:[engine(),notTested("tcm","TCM · Transmission","Transmission applicability not verified")];
 return [...drive,...common,...(era==="Hybrid"||era==="BEV"?[unavailable("bms","BMS · Battery management","Licensed high-voltage read access not established")]:[])];
}
export function canDiscover(era:InspectionArchitecture,device:string,locked:boolean){return era!=="Mechanical"&&device==="SIMULATED_CONNECTED"&&!locked}
export function parseScan(value:string,era:InspectionArchitecture):Scan|null{try{const s=JSON.parse(value) as Scan;return s?.architecture===era&&s.source==="SYNTHETIC_FIXTURE"&&Array.isArray(s.modules)?s:null}catch{return null}}
export function parseSavedFaults(value:string,era:InspectionArchitecture):SavedFault[]{try{const r=JSON.parse(value) as SavedFault[];return Array.isArray(r)?r.filter(x=>x.architecture===era&&x.source==="SYNTHETIC_FIXTURE"):[]}catch{return []}}
export function buildScan(era:InspectionArchitecture,id:string,capturedAt:string,protectedPreview=false):Scan{return {id,architecture:era,capturedAt,source:"SYNTHETIC_FIXTURE",modules:discoverModules(era,protectedPreview)}}
export function savedFault(scan:Scan,moduleId:string,code:string,now:string):SavedFault|null{
 const m=scan.modules.find(m=>m.id===moduleId&&m.state==="AVAILABLE"),fault=m?.faults.find(f=>f.code===code);
 return m&&fault?{scanId:scan.id,architecture:scan.architecture,moduleId:m.id,moduleName:m.name,capturedAt:scan.capturedAt,source:scan.source,fault,savedAt:now}:null;
}
