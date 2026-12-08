import type {Vehicle,Track} from "./demo";
export const powertrains=["Petrol","Diesel","CNG","Hybrid","Electric","Carburetor"] as const;
export type Powertrain=typeof powertrains[number];
export type ProfileInput={open:boolean;registration:string;make:string;model:string;year:string;trim:string;powertrain:Powertrain|"";
 lookup:"idle"|"loading"|"found"|"not-found"|"timeout";fixtureId:string};
export const blankProfile=():ProfileInput=>({open:false,registration:"",make:"",model:"",year:"",trim:"",powertrain:"",lookup:"idle",fixtureId:""});
export type Architecture="Mechanical"|"ICE"|"CNG"|"Hybrid"|"BEV";
export function architecture(year:number,powertrain:string):Architecture{
 if(powertrain==="Electric")return "BEV";
 if(powertrain==="Hybrid")return "Hybrid";
 if(powertrain==="Carburetor"||year<2010)return "Mechanical";
 if(powertrain==="CNG")return "CNG";
 return "ICE";
}
export function vehicleArchitecture(v?:Vehicle):Architecture{
 if(!v)return "ICE";
 if(v.era==="Mechanical")return "Mechanical";
 return architecture(v.year,v.powertrain||v.era);
}
export const kitLabels:Record<Architecture,string>={Mechanical:"Mechanical / analog compression and vacuum kit",ICE:"Bidirectional OBD-II telemetry kit",CNG:"Bidirectional OBD-II telemetry kit",Hybrid:"High-voltage BMS and thermal loop kit",BEV:"High-voltage BMS and thermal loop kit"};
export function diagnosticKit(v?:Vehicle){return v?kitLabels[vehicleArchitecture(v)]:"Vehicle profile required"}
export function kitTags(era:string):string[]{return era==="Mechanical"?["ANALOG"]:era==="Hybrid"?["OBD","BMS"]:era==="Electric"?["BMS"]:["OBD"]}
export function bookingKit(track:Track,v?:Vehicle){return track==="audit"?"OEM parts / labour reference and representation checklist":track==="ppi"?"Paint-depth and multi-module inspection + "+diagnosticKit(v):diagnosticKit(v)}
export function profileValid(p:ProfileInput){const y=Number(p.year);return !!(p.make.trim()&&p.model.trim()&&p.trim.trim()&&/^\d{4}$/.test(p.year)&&Number.isInteger(y)&&y>=1900&&y<=new Date().getFullYear()+1&&powertrains.includes(p.powertrain as Powertrain))}
export function normalizedDemoRegistration(value:string){return value.toUpperCase().replace(/[^A-Z0-9]/g,"")}
export function fixtureProfile(v:Vehicle):Pick<ProfileInput,"make"|"model"|"year"|"trim"|"powertrain"|"fixtureId">{
 const [make,...model]=v.name.split(" ");
 return {make,model:model.join(" "),year:String(v.year),trim:v.trim,powertrain:(v.powertrain||v.era) as Powertrain,fixtureId:v.id}
}
