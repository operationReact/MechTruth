import type {InspectionArchitecture} from "./inspection-matrix";
import type {Scan} from "./ecu-discovery";
export type Point={second:number;actual:number|null;target:number|null};
export type Trend={id:string;moduleId:string;label:string;unit:string;points:Point[]};
export type Snapshot={id:string;scanId:string;architecture:InspectionArchitecture;capturedAt:string;source:"SYNTHETIC_FIXTURE";trend:Trend};
const series=(id:string,moduleId:string,label:string,unit:string,actual:(number|null)[],target:(number|null)[]):Trend=>({id,moduleId,label,unit,points:actual.map((v,i)=>({second:i*5,actual:v,target:target[i]??null}))});
// Fictional chart fixtures, not OEM thresholds, instructions or measured data.
const fixtures=[
 series("engine-speed","ecm","Engine speed","rpm",[800,840,860,null,820],[850,850,850,850,850]),
 series("coolant","ecm","Coolant temperature","°C",[78,79,80,81,82],[null,null,null,null,null]),
 series("aux-voltage","bcm","Auxiliary voltage","V",[12.1,12.2,null,12.3,12.2],[null,null,null,null,null]),
 series("cabin-temp","hvac","Cabin temperature","°C",[28,27,26,25,24],[24,24,24,24,24]),
 series("ev-speed","evc","Electric drive speed","rpm",[0,120,150,null,100],[null,null,null,null,null])
];
export function availableTrends(scan:Scan|null){return scan?fixtures.filter(f=>scan.modules.some(m=>m.id===f.moduleId&&m.state==="AVAILABLE")):[]}
export function activePreview(scan:Scan|null,moduleId:string){
 const readable=scan?.modules.some(m=>m.id===moduleId&&m.state==="AVAILABLE")??false;
 return readable&&["ecm","hvac"].includes(moduleId)?"FIXTURE_PREVIEW":"UNAVAILABLE";
}
export function readSnapshots(raw:string,era:InspectionArchitecture):Snapshot[]{try{const rows=JSON.parse(raw) as Snapshot[];return Array.isArray(rows)?rows.filter(x=>x.architecture===era&&x.source==="SYNTHETIC_FIXTURE"&&Array.isArray(x.trend?.points)):[]}catch{return []}}
export function buildSnapshot(scan:Scan,trendId:string,id:string,at:string):Snapshot|null{
 const trend=availableTrends(scan).find(t=>t.id===trendId);
 return trend?{id,scanId:scan.id,architecture:scan.architecture,capturedAt:at,source:"SYNTHETIC_FIXTURE",trend}:null;
}
export function segments(points:Point[],field:"actual"|"target"):Point[][]{
 const runs:Point[][]=[];let run:Point[]=[];
 for(const p of points){const v=p[field];if(v===null||!Number.isFinite(v)){if(run.length)runs.push(run);run=[]}else run.push(p)}
 if(run.length)runs.push(run);return runs;
}
