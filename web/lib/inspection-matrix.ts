// PRD v1.8 §§3.1–3.2 and 6.2. Illustrative inspection scope, not OEM procedures or safety limits.
export const architectures=["Mechanical","EFI","ICE","CNG","Hybrid","BEV"] as const;
export type InspectionArchitecture=typeof architectures[number];
export const architectureLabels:Record<InspectionArchitecture,string>={Mechanical:"Mechanical / carburetor",EFI:"Early EFI",ICE:"Modern ICE · BS4/BS6 petrol or diesel",CNG:"CNG",Hybrid:"Hybrid",BEV:"Battery electric (BEV)"};
export const subsystems=["Powertrain & drivetrain","Electronic control architecture","Chassis, suspension & steering","ADAS & active safety","Thermal management & cabin HVAC","Body, cabin & infotainment"] as const;
type Subsystem=typeof subsystems[number];
export type InspectionItem={id:string;subsystem:Subsystem;label:string;method:"PHYSICAL"|"ANALOG"|"ECU_READ"|"BMS_READ"|"APPLICABILITY"};
const item=(id:string,subsystem:Subsystem,label:string,method:InspectionItem["method"]):InspectionItem=>({id,subsystem,label,method});
const [power,electronic,chassis,safety,thermal,body]=subsystems;
const shared=(modern:boolean):InspectionItem[]=>[
 item("chassis-visual",chassis,"Brakes and steering", "PHYSICAL"),
 item("suspension",chassis,"Suspension and tyre condition","PHYSICAL"),
 item("safety-applicability",safety,"ADAS / restraint equipment applicability","APPLICABILITY"),
 item("safety-observation",safety,"Safety-system warning indicators",modern?"ECU_READ":"PHYSICAL"),
 item("hvac",thermal,"HVAC / thermal",modern?"ECU_READ":"PHYSICAL"),
 item("body-visual",body,"Body and cabin observations","PHYSICAL"),
 item("auxiliary",body,"12V auxiliary and charging condition","ANALOG"),
 item("identity",body,"Visual and identity","PHYSICAL")
];
const mechanical=[
 item("compression",power,"Compression / leak-down","ANALOG"),
 item("vacuum",power,"Intake vacuum","ANALOG"),
 item("fuel",power,"Fuel delivery","ANALOG"),
 item("gearbox",power,"Manual gearbox / drivetrain condition","PHYSICAL"),
 item("ignition",electronic,"Ignition and electrical circuits","ANALOG"),
 item("loom",electronic,"Wiring and relays","PHYSICAL")
];
const modern=[
 item("engine",power,"Engine / fuel","ECU_READ"),
 item("transmission",power,"Transmission / drivetrain applicability","APPLICABILITY"),
 item("emissions",power,"Emission-control equipment applicability","APPLICABILITY"),
 item("ecu",electronic,"Accessible ECU modules","ECU_READ"),
 item("network",electronic,"Communication and voltage observations","ECU_READ")
];
const hv=[
 item("bms",power,"Authorized BMS read","BMS_READ"),
 item("inverter",power,"Inverter and traction drivetrain applicability","APPLICABILITY"),
 item("hv-thermal",thermal,"Battery / inverter thermal loop","BMS_READ"),
 item("regen",chassis,"Regenerative braking applicability","APPLICABILITY")
];
const matrices:Record<InspectionArchitecture,InspectionItem[]>={
 Mechanical:[...mechanical,...shared(false)],
 EFI:[...mechanical.filter(i=>i.id!=="ignition"),item("efi-ignition",electronic,"Electronic injection / ignition observations","ECU_READ"),item("efi-access",electronic,"Supported ECU read","ECU_READ"),...shared(false)],
 ICE:[...modern,...shared(true)],
 CNG:[...modern,item("cng",power,"Fuel architecture and CNG applicability","APPLICABILITY"),...shared(true)],
 Hybrid:[...modern,...hv,...shared(true)],
 BEV:[...hv,item("charge",power,"Charging-system applicability","APPLICABILITY"),item("ev-ecu",electronic,"Accessible EV control modules","ECU_READ"),item("ev-network",electronic,"Communication and voltage observations","ECU_READ"),...shared(true)]
};
export function isArchitecture(value:string):value is InspectionArchitecture{return architectures.includes(value as InspectionArchitecture)}
export function inspectionItems(era:string):InspectionItem[]{return isArchitecture(era)?matrices[era]:[]}
export const inspectionStatuses=["PENDING","OBSERVED","NOT_TESTED","UNAVAILABLE","NOT_APPLICABLE"] as const;
export type InspectionStatus=typeof inspectionStatuses[number];
export const inspectionStatusLabels:Record<InspectionStatus,string>={PENDING:"Pending",OBSERVED:"Sample observation",NOT_TESTED:"Not tested",UNAVAILABLE:"Unavailable / unsupported",NOT_APPLICABLE:"Not applicable (explain)"};
export const requiresReason=(status:string)=>["NOT_TESTED","UNAVAILABLE","NOT_APPLICABLE"].includes(status);
export function inspectionKey(era:string,itemId:string,field:"status"|"reason"){return "matrix:v1:"+era+":"+itemId+":"+field}
export function inspectionComplete(items:InspectionItem[],read:(key:string)=>string,era:string){
 return items.length>0&&items.every(i=>{const status=read(inspectionKey(era,i.id,"status"));return status==="OBSERVED"||requiresReason(status)&&!!read(inspectionKey(era,i.id,"reason")).trim()});
}
export function inspectionReviewed(items:InspectionItem[],read:(key:string)=>string,era:string){
 return items.filter(i=>{const status=read(inspectionKey(era,i.id,"status"));return status==="OBSERVED"||requiresReason(status)&&!!read(inspectionKey(era,i.id,"reason")).trim()}).length;
}
// Keep unrelated workflow state, archive diagnostic data, invalidate active proof/review on architecture correction.
// No previous positional checklist data is migrated as it has no reliable architecture/item identity.
export function architectureChange(flags:Record<string,string>,bookingId:string,from:string,to:string,now:string):Record<string,string>{
 if(!isArchitecture(to)||from===to||["REVIEW_PENDING","APPROVED"].includes(flags[bookingId+":report"]||""))return flags;
 const prefix=bookingId+":",next={...flags},archived:Record<string,string>={};
 for(const [k,value] of Object.entries(flags)){
  if(!k.startsWith(prefix))continue;
  const field=k.slice(prefix.length);
  if(/^(matrix:|ecu:|telemetry:|gateway:|check\d+$|reason\d+$|ppi\d+$|analog|snapshot|device$|evidence|severity$|finding|report$|reviewNote$|baseline$)/.test(field)){archived[field]=value;delete next[k]}
 }
 next[prefix+"era"]=to;
 let history:unknown[]=[];try{const old=JSON.parse(flags[prefix+"architectureHistory"]||"[]");if(Array.isArray(old))history=old}catch{}
 next[prefix+"architectureHistory"]=JSON.stringify([...history,{from,to,at:now,archived}]);
 return next;
}
