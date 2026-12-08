export const organizations=[{id:"fleet-a",name:"Demo Fleet A",allowance:5},{id:"fleet-b",name:"Demo Fleet B",allowance:3}] as const;
export const fleetVehicles=[{id:"fleet-car-01",org:"fleet-a",name:"Maruti Suzuki Dzire",year:2022,era:"Petrol",plate:"FLEET DEMO • A01"},{id:"fleet-car-02",org:"fleet-a",name:"Tata Nexon EV",year:2024,era:"Electric",plate:"FLEET DEMO • A02"},{id:"fleet-car-03",org:"fleet-b",name:"Hyundai i20",year:2023,era:"Petrol",plate:"FLEET DEMO • B01"}];
export const fleetAudits=[
 {id:"audit-01",org:"fleet-a",vehicleId:"fleet-car-01",invoice:"DEMO-INV-A01",lines:[{item:"Sample service labour",original:120000,audited:100000},{item:"Sample filter",original:80000,audited:70000}],initial:"REVIEWED"},
 {id:"audit-02",org:"fleet-b",vehicleId:"fleet-car-03",invoice:"DEMO-INV-B01",lines:[{item:"Sample inspection",original:100000,audited:90000},{item:"Sample component",original:150000,audited:130000}],initial:"REVIEWED"},
 {id:"audit-03",org:"fleet-a",vehicleId:"fleet-car-02",invoice:"DEMO-INV-A02",lines:[{item:"Sample diagnostic fee",original:150000,audited:null},{item:"Sample workshop labour",original:100000,audited:null}],initial:"NOT_SUBMITTED"},
 {id:"audit-04",org:"fleet-b",vehicleId:"fleet-car-03",invoice:"DEMO-INV-B02",lines:[{item:"Sample inspection",original:90000,audited:null}],initial:"NOT_SUBMITTED"}
];
export type FleetAudit=typeof fleetAudits[number];
export function auditState(a:FleetAudit,flags:Record<string,string>){return flags[a.org+":"+a.id+":state"]||a.initial}
export function totals(a:FleetAudit){const original=a.lines.reduce((n,l)=>n+l.original,0);const audited=a.lines.some(l=>l.audited===null)?null:a.lines.reduce((n,l)=>n+(l.audited??0),0);return {original,audited,difference:audited===null?null:original-audited}}
export function submittedAudits(org:string,flags:Record<string,string>){return fleetAudits.filter(a=>a.org===org&&auditState(a,flags)!=="NOT_SUBMITTED")}
