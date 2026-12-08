export const inventory = [
  {
    "id": "C01",
    "phase": "P1",
    "title": "Home",
    "pattern": "/app"
  },
  {
    "id": "C02",
    "phase": "P1",
    "title": "Phone/OTP",
    "pattern": "/app/auth"
  },
  {
    "id": "C03",
    "phase": "P1",
    "title": "My Garage",
    "pattern": "/app/garage"
  },
  {
    "id": "C04",
    "phase": "P1",
    "title": "Add vehicle",
    "pattern": "/app/garage/add"
  },
  {
    "id": "C05",
    "phase": "P1",
    "title": "Vehicle profile",
    "pattern": "/app/garage/:vehicleId"
  },
  {
    "id": "C06",
    "phase": "P2",
    "title": "Fault Check",
    "pattern": "/app/book/fault"
  },
  {
    "id": "C07",
    "phase": "P2",
    "title": "Quote Audit",
    "pattern": "/app/book/audit"
  },
  {
    "id": "C08",
    "phase": "P2",
    "title": "Used-Car PPI",
    "pattern": "/app/book/ppi"
  },
  {
    "id": "C09",
    "phase": "P2",
    "title": "Service location",
    "pattern": "/app/book/location"
  },
  {
    "id": "C10",
    "phase": "P2",
    "title": "Smart scheduling",
    "pattern": "/app/book/schedule"
  },
  {
    "id": "C11",
    "phase": "P2",
    "title": "Booking review",
    "pattern": "/app/book/review"
  },
  {
    "id": "C12",
    "phase": "P2",
    "title": "Proxy mandate",
    "pattern": "/app/book/proxy"
  },
  {
    "id": "C13",
    "phase": "P2",
    "title": "Payment",
    "pattern": "/app/book/payment"
  },
  {
    "id": "C14",
    "phase": "P2",
    "title": "Confirmation",
    "pattern": "/app/book/confirmation/:bookingId"
  },
  {
    "id": "C15",
    "phase": "P2",
    "title": "My bookings",
    "pattern": "/app/activity"
  },
  {
    "id": "C16",
    "phase": "P2",
    "title": "Live service tracking",
    "pattern": "/app/activity/:bookingId"
  },
  {
    "id": "C17",
    "phase": "P3",
    "title": "Visual Truth Report",
    "pattern": "/app/reports/:reportId"
  },
  {
    "id": "C18",
    "phase": "P3",
    "title": "Finding detail",
    "pattern": "/app/reports/:reportId/findings/:findingId"
  },
  {
    "id": "C19",
    "phase": "P3",
    "title": "Audited quotation",
    "pattern": "/app/quotes/:quoteId"
  },
  {
    "id": "C20",
    "phase": "P3",
    "title": "Repair authorization",
    "pattern": "/app/quotes/:quoteId/decision"
  },
  {
    "id": "C21",
    "phase": "P3",
    "title": "PPI dossier",
    "pattern": "/app/ppi/:reportId"
  },
  {
    "id": "C22",
    "phase": "P3",
    "title": "VIN Health Locker",
    "pattern": "/app/garage/:vehicleId/locker"
  },
  {
    "id": "C23",
    "phase": "P3",
    "title": "Document viewer",
    "pattern": "/app/documents/:documentId"
  },
  {
    "id": "C24",
    "phase": "P3",
    "title": "Share/export",
    "pattern": "/app/garage/:vehicleId/share"
  },
  {
    "id": "C25",
    "phase": "P4",
    "title": "Ownership Shield plans",
    "pattern": "/app/shield/plans"
  },
  {
    "id": "C26",
    "phase": "P4",
    "title": "My membership",
    "pattern": "/app/shield"
  },
  {
    "id": "C27",
    "phase": "P4",
    "title": "Billing/renewals",
    "pattern": "/app/shield/billing"
  },
  {
    "id": "C28",
    "phase": "P4",
    "title": "Maintenance intelligence",
    "pattern": "/app/garage/:vehicleId/maintenance"
  },
  {
    "id": "C29",
    "phase": "P4",
    "title": "Notifications",
    "pattern": "/app/notifications"
  },
  {
    "id": "C30",
    "phase": "P4",
    "title": "Account",
    "pattern": "/app/account"
  },
  {
    "id": "C31",
    "phase": "P4",
    "title": "Support",
    "pattern": "/app/support"
  },
  {
    "id": "C32",
    "phase": "P4",
    "title": "Privacy/consent",
    "pattern": "/app/account/privacy"
  },
  {
    "id": "A01",
    "phase": "P5",
    "title": "Advocate access",
    "pattern": "/advocate/login"
  },
  {
    "id": "A02",
    "phase": "P5",
    "title": "Today",
    "pattern": "/advocate"
  },
  {
    "id": "A03",
    "phase": "P5",
    "title": "Assignments",
    "pattern": "/advocate/jobs"
  },
  {
    "id": "A04",
    "phase": "P5",
    "title": "Assignment detail",
    "pattern": "/advocate/jobs/:bookingId"
  },
  {
    "id": "A05",
    "phase": "P5",
    "title": "Navigation/check-in",
    "pattern": "/advocate/jobs/:bookingId/check-in"
  },
  {
    "id": "A06",
    "phase": "P5",
    "title": "Vehicle baseline",
    "pattern": "/advocate/jobs/:bookingId/baseline"
  },
  {
    "id": "A07",
    "phase": "P5",
    "title": "Inspection checklist",
    "pattern": "/advocate/jobs/:bookingId/checklist"
  },
  {
    "id": "A08",
    "phase": "P5",
    "title": "Diagnostic connection",
    "pattern": "/advocate/jobs/:bookingId/device"
  },
  {
    "id": "A09",
    "phase": "P5",
    "title": "Live telemetry",
    "pattern": "/advocate/jobs/:bookingId/telemetry"
  },
  {
    "id": "A10",
    "phase": "P5",
    "title": "Analog measurements",
    "pattern": "/advocate/jobs/:bookingId/measurements"
  },
  {
    "id": "A11",
    "phase": "P5",
    "title": "Evidence capture",
    "pattern": "/advocate/jobs/:bookingId/capture"
  },
  {
    "id": "A12",
    "phase": "P5",
    "title": "Evidence library",
    "pattern": "/advocate/jobs/:bookingId/evidence"
  },
  {
    "id": "A13",
    "phase": "P5",
    "title": "Finding editor",
    "pattern": "/advocate/jobs/:bookingId/findings/:findingId"
  },
  {
    "id": "A14",
    "phase": "P6",
    "title": "OCR review",
    "pattern": "/advocate/jobs/:bookingId/ocr"
  },
  {
    "id": "A15",
    "phase": "P6",
    "title": "OEM matching",
    "pattern": "/advocate/jobs/:bookingId/benchmarks"
  },
  {
    "id": "A16",
    "phase": "P6",
    "title": "Audit workspace",
    "pattern": "/advocate/jobs/:bookingId/audit"
  },
  {
    "id": "A17",
    "phase": "P6",
    "title": "Proxy verification",
    "pattern": "/advocate/jobs/:bookingId/mandate"
  },
  {
    "id": "A18",
    "phase": "P6",
    "title": "Negotiation",
    "pattern": "/advocate/jobs/:bookingId/negotiation"
  },
  {
    "id": "A19",
    "phase": "P6",
    "title": "Additional work",
    "pattern": "/advocate/jobs/:bookingId/changes"
  },
  {
    "id": "A20",
    "phase": "P6",
    "title": "Post-repair verification",
    "pattern": "/advocate/jobs/:bookingId/verification"
  },
  {
    "id": "A21",
    "phase": "P6",
    "title": "PPI workspace",
    "pattern": "/advocate/jobs/:bookingId/ppi"
  },
  {
    "id": "A22",
    "phase": "P6",
    "title": "Report builder",
    "pattern": "/advocate/jobs/:bookingId/report"
  },
  {
    "id": "A23",
    "phase": "P6",
    "title": "Offline sync",
    "pattern": "/advocate/sync"
  },
  {
    "id": "A24",
    "phase": "P6",
    "title": "Professional profile",
    "pattern": "/advocate/profile"
  },
  {
    "id": "A25",
    "phase": "P6",
    "title": "Availability",
    "pattern": "/advocate/availability"
  },
  {
    "id": "D01",
    "phase": "P7",
    "title": "Staff access",
    "pattern": "/ops/login"
  },
  {
    "id": "D02",
    "phase": "P7",
    "title": "Overview",
    "pattern": "/ops"
  },
  {
    "id": "D03",
    "phase": "P7",
    "title": "Bookings",
    "pattern": "/ops/bookings"
  },
  {
    "id": "D04",
    "phase": "P7",
    "title": "Booking details",
    "pattern": "/ops/bookings/:bookingId"
  },
  {
    "id": "D05",
    "phase": "P7",
    "title": "Dispatch board",
    "pattern": "/ops/dispatch"
  },
  {
    "id": "D06",
    "phase": "P7",
    "title": "Matching/reassignment",
    "pattern": "/ops/dispatch/:bookingId"
  },
  {
    "id": "D07",
    "phase": "P7",
    "title": "Zone/capacity",
    "pattern": "/ops/zones"
  },
  {
    "id": "D08",
    "phase": "P7",
    "title": "Advocates",
    "pattern": "/ops/advocates"
  },
  {
    "id": "D09",
    "phase": "P7",
    "title": "Advocate detail",
    "pattern": "/ops/advocates/:advisorId"
  },
  {
    "id": "D10",
    "phase": "P7",
    "title": "Credentials/kits",
    "pattern": "/ops/credentials"
  },
  {
    "id": "D11",
    "phase": "P7",
    "title": "Customers",
    "pattern": "/ops/customers"
  },
  {
    "id": "D12",
    "phase": "P7",
    "title": "VIN records",
    "pattern": "/ops/vehicles"
  },
  {
    "id": "D13",
    "phase": "P7",
    "title": "Review queue",
    "pattern": "/ops/reviews"
  },
  {
    "id": "D14",
    "phase": "P7",
    "title": "Truth Report review",
    "pattern": "/ops/reviews/:reportId"
  },
  {
    "id": "D15",
    "phase": "P7",
    "title": "Quote audit review",
    "pattern": "/ops/audits/:quoteId"
  },
  {
    "id": "D16",
    "phase": "P7",
    "title": "Data Control Center",
    "pattern": "/ops/intelligence"
  },
  {
    "id": "D17",
    "phase": "P7",
    "title": "Vehicle/parts catalogue",
    "pattern": "/ops/intelligence/catalogue"
  },
  {
    "id": "D18",
    "phase": "P7",
    "title": "OEM benchmarks",
    "pattern": "/ops/intelligence/benchmarks"
  },
  {
    "id": "D19",
    "phase": "P7",
    "title": "Diagnostic templates/rules",
    "pattern": "/ops/intelligence/templates"
  },
  {
    "id": "D20",
    "phase": "P7",
    "title": "Subscriptions",
    "pattern": "/ops/subscriptions"
  },
  {
    "id": "D21",
    "phase": "P7",
    "title": "Finance",
    "pattern": "/ops/finance"
  },
  {
    "id": "D22",
    "phase": "P7",
    "title": "Support/disputes",
    "pattern": "/ops/support"
  },
  {
    "id": "D23",
    "phase": "P7",
    "title": "Notifications",
    "pattern": "/ops/notifications"
  },
  {
    "id": "D24",
    "phase": "P7",
    "title": "Permissions/audit",
    "pattern": "/ops/security"
  },
  {
    "id": "D25",
    "phase": "P7",
    "title": "Integration health",
    "pattern": "/ops/integrations"
  },
  {
    "id": "D26",
    "phase": "P7",
    "title": "Analytics",
    "pattern": "/ops/analytics"
  },
  {
    "id": "D27",
    "phase": "P7",
    "title": "Fleet organizations",
    "pattern": "/ops/fleets"
  },
  {
    "id": "F01",
    "phase": "P8",
    "title": "Overview",
    "pattern": "/fleet"
  },
  {
    "id": "F02",
    "phase": "P8",
    "title": "Vehicles",
    "pattern": "/fleet/vehicles"
  },
  {
    "id": "F03",
    "phase": "P8",
    "title": "Vehicle detail",
    "pattern": "/fleet/vehicles/:vehicleId"
  },
  {
    "id": "F04",
    "phase": "P8",
    "title": "Bulk invoice upload",
    "pattern": "/fleet/upload"
  },
  {
    "id": "F05",
    "phase": "P8",
    "title": "Audit queue",
    "pattern": "/fleet/audits"
  },
  {
    "id": "F06",
    "phase": "P8",
    "title": "Audit report",
    "pattern": "/fleet/audits/:auditId"
  },
  {
    "id": "F07",
    "phase": "P8",
    "title": "Reimbursement",
    "pattern": "/fleet/reimbursements"
  },
  {
    "id": "F08",
    "phase": "P8",
    "title": "Organization settings",
    "pattern": "/fleet/settings"
  },
  {
    "id": "W01",
    "phase": "P1",
    "title": "Marketing homepage",
    "pattern": "/"
  },
  {
    "id": "W02",
    "phase": "P1",
    "title": "Service detail template",
    "pattern": "/services/:track"
  },
  {
    "id": "W03",
    "phase": "P1",
    "title": "Policy template",
    "pattern": "/legal/:document"
  },
  {
    "id": "W04",
    "phase": "P1",
    "title": "Contact/help",
    "pattern": "/contact"
  }
,
  {"id":"E01","phase":"P1","title":"Application welcome","pattern":"/welcome"},
  {"id":"E02","phase":"P8","title":"Corporate login","pattern":"/fleet/login"}
] as const;
export type Screen = typeof inventory[number];
const samples: Record<string,string[]> = {vehicleId:["car-01","car-02","car-03","car-runtime"],bookingId:["MT-2401","MT-2402","MT-2403","MT-DEMO"],reportId:["report-01","ppi-01","report-02","report-demo"],findingId:["finding-01","finding-02"],quoteId:["quote-01"],documentId:["doc-01"],advisorId:["advisor-01","advisor-02"],auditId:["audit-01","audit-02","audit-03","audit-04"],track:["fault","audit","ppi"],document:["privacy","terms"]};
export const implemented = inventory.filter(s=>["C","W","A","D","F","E"].includes(s.id[0]));
export function pathsFor(s:Screen):string[] {
  let paths=[s.pattern as string];
  for(const name of [...s.pattern.matchAll(/:([A-Za-z]+)/g)].map(m=>m[1])) paths=paths.flatMap(p=>((s.id==="F03"&&name==="vehicleId"?["fleet-car-01","fleet-car-02","fleet-car-03"]:samples[name])??["demo"]).map(v=>p.replace(":"+name,v)));
  return paths;
}
export function url(id:string, overrides:Record<string,string>={}):string {
  const s=inventory.find(s=>s.id===id);
  if(!s)throw Error("Unknown screen "+id);
  // Runtime booking IDs use a pre-exported shell, including in the Android preview.
  const runtimeBooking=s.pattern.includes(":bookingId")&&overrides.bookingId&&!samples.bookingId.includes(overrides.bookingId)?overrides.bookingId:undefined;
  const runtimeVehicle=s.id!=="F03"&&s.pattern.includes(":vehicleId")&&overrides.vehicleId&&!samples.vehicleId.includes(overrides.vehicleId)?overrides.vehicleId:undefined;
  const params:Record<string,string>={...overrides,...(runtimeBooking?{bookingId:"MT-DEMO"}:{}),...(runtimeVehicle?{vehicleId:"car-runtime"}:{})};
  const path=s.pattern.replace(/:([A-Za-z]+)/g,(_,k)=>params[k]??(s.id==="F03"&&k==="vehicleId"?"fleet-car-01":samples[k]?.[0])??"demo").replace(/\/$/,"")+"/";
  const query=[runtimeBooking?"bookingId="+encodeURIComponent(runtimeBooking):"",runtimeVehicle?"vehicleId="+encodeURIComponent(runtimeVehicle):""].filter(Boolean).join("&");
  return query?path+"?"+query:path;
}
export function resolve(path:string) {
  const cleaned=path.replace(/\/$/,"")||"/";
  for(const s of [...inventory].sort((a,b)=>Number(a.pattern.includes(":"))-Number(b.pattern.includes(":")))){
    const params:Record<string,string>={};
    const a=s.pattern.split("/"),b=cleaned.split("/");
    if(a.length!==b.length)continue;
    if(a.every((x,i)=>x.startsWith(":")?(params[x.slice(1)]=b[i],true):x===b[i]))return {screen:s,params};
  }
  return null;
}
