import type {Booking} from "./demo";
import {kitTags} from "./vehicle-profile";
export const staffRoles=["Administrator","Dispatcher","Reviewer","Data steward","Finance","Support"] as const;
export type StaffRole=typeof staffRoles[number];
const allowed:Record<StaffRole,string[]>={
 Administrator:Array.from({length:27},(_,i)=>"D"+String(i+1).padStart(2,"0")),
 Dispatcher:["D01","D02","D03","D04","D05","D06","D07","D08","D09","D10"],
 Reviewer:["D01","D02","D13","D14","D15"],
 "Data steward":["D01","D02","D12","D16","D17","D18","D19"],
 Finance:["D01","D02","D20","D21","D26","D27"],
 Support:["D01","D02","D03","D04","D11","D22","D23"]
};
export function canOpen(role:string,id:string){return (allowed[role as StaffRole]??[]).includes(id)}
export const advisors=[
 {id:"advisor-01",name:"Advocate 01",zone:"Central",tags:["OBD","ANALOG","PAINT","PROXY"],proximity:.95,oem:.8,active:true},
 {id:"advisor-02",name:"Advocate 02",zone:"Adjacent",tags:["OBD","BMS"],proximity:.7,oem:.75,active:true}
];
export const reportCases:Record<string,string>={"report-01":"MT-2401","report-02":"MT-2402","ppi-01":"MT-2403","report-demo":"MT-DEMO"};
export const reportFor=(bookingId:string)=>Object.keys(reportCases).find(k=>reportCases[k]===bookingId)||"report-demo";
export function slotParts(s:string){const m=s.match(/^(\d{2} Dec) · (\d{2}):(\d{2}) (AM|PM)$/);if(!m)return null;return {day:m[1],start:(Number(m[2])%12+(m[4]==="PM"?12:0))*60+Number(m[3])}}
export function candidates(b:Booking,bookings:Booking[],era:string,flags:Record<string,string>){
 const target=slotParts(b.slot);
 const required=b.track==="ppi"?["PAINT",...kitTags(era)]:b.track==="audit"?["PROXY"]:kitTags(era);
 return advisors.map(a=>{
 const others=bookings.filter(x=>x.id!==b.id&&x.advisor===a.name&&x.status!=="REPORT_DELIVERED"&&x.status!=="CANCELLED");
 const visits=others.filter(x=>x.mode==="ONSITE"&&slotParts(x.slot)?.day===target?.day);
 const overlap=!!target&&visits.some(x=>{const t=slotParts(x.slot);return !!t&&Math.abs(t.start-target.start)<90});
 const load=Math.max(0,1-visits.length/5);
 const reasons:string[]=[];
 if(!a.active||flags[a.id+":credential"]==="EXPIRED")reasons.push("Inactive or expired credential");
 if(!required.every(t=>a.tags.includes(t)))reasons.push("Required kit / skill missing");
 if(b.mode==="ONSITE"&&!target)reasons.push("No confirmed visit slot");
 if(b.mode==="ONSITE"&&visits.length>=4)reasons.push("Standard capacity reserved (4 + 1 escalation)");
 if(overlap)reasons.push("Overlapping 90-minute allocation");
 if(b.status==="REPORT_DELIVERED"||b.status==="CANCELLED")reasons.push("Closed case");
 return {...a,required,visits:visits.length,load,reasons,score:.5*a.proximity+.3*a.oem+.2*load};
 }).sort((a,b)=>b.score-a.score||a.id.localeCompare(b.id))
}
