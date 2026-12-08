import fs from "node:fs";import assert from "node:assert/strict";
const reg=JSON.parse(fs.readFileSync(new URL("../docs/requirements-traceability.json",import.meta.url),"utf8"));
const src=fs.readFileSync(new URL("../web/lib/screens.ts",import.meta.url),"utf8");
const inv=JSON.parse(src.slice(src.indexOf("["),src.indexOf("] as const")+1));
const unique=(xs,label)=>assert.equal(new Set(xs).size,xs.length,"Duplicate "+label);
const sort=xs=>[...xs].sort();
const req=reg.requirements;const tickets=new Set(req.map(r=>r.issue));const ids=new Set(inv.map(s=>s.id));
unique(inv.map(s=>s.id),"route IDs");unique(req.map(r=>r.id),"requirements");unique(req.map(r=>r.issue),"tickets");
assert.deepEqual(sort(req.filter(r=>/^FR-/.test(r.id)).map(r=>r.id)),sort(Array.from({length:11},(_,i)=>"FR-"+(i+1))),"Missing FR");
assert.deepEqual(sort(reg.businessRequirements.map(r=>r.id)),sort(Array.from({length:13},(_,i)=>"BR-"+String(i+1).padStart(2,"0"))),"Missing BR");
for(const r of [...reg.businessRequirements,...reg.technicalClauses])assert(r.tickets.length&&r.tickets.every(t=>tickets.has(t)),"Unmapped "+r.id);
assert.deepEqual(sort(reg.existingScreens.map(s=>s.id)),sort(inv.map(s=>s.id)),"Route inventory changed: update traceability");
for(const s of reg.existingScreens){const route=inv.find(x=>x.id===s.id);assert.equal(s.route,route.pattern,"Route changed: "+s.id);assert(s.tickets.length&&s.tickets.every(t=>tickets.has(t)),"Unmapped "+s.id);assert.deepEqual(sort(s.tickets),sort(req.filter(r=>r.screenIds.includes(s.id)).map(r=>r.issue)),"Reverse mapping mismatch "+s.id);}
const planned=reg.proposedViews;unique(planned.map(s=>s.id),"planned views");
assert.deepEqual(sort(planned.map(s=>s.id)),sort(req.flatMap(r=>r.plannedViews.map(s=>s.id))),"Proposed view mapping mismatch");
for(const s of planned){assert(!ids.has(s.id),"Planned ID collides with implemented route "+s.id);assert(s.tickets.length&&s.tickets.every(t=>tickets.has(t)),"Unmapped planned view "+s.id);}
const allCriteria=req.flatMap(r=>r.criteria);unique(allCriteria.map(c=>c.id),"criterion IDs");unique(allCriteria.flatMap(c=>[c.positiveTest,c.negativeTest]),"criterion test IDs");
for(const r of req){assert(r.criteria.length>0&&r.screenIds.every(id=>ids.has(id)),"Missing criteria or invalid screen "+r.id);for(const c of r.criteria){assert(c.positiveTest&&c.negativeTest&&Array.isArray(c.evidence),"Missing test/evidence slots");if(c.mockStatus==="VERIFIED"||c.productionStatus==="VERIFIED")assert(c.evidence.length,"Verified without evidence "+c.id);}}
for(const s of [...reg.existingScreens,...planned])assert.equal(s.testIds.length,5,"Missing screen test IDs "+s.id);
console.log("TRACEABILITY PASS: "+inv.length+" existing routes, "+planned.length+" proposed views, "+req.length+" issues, "+allCriteria.length+" criteria, "+reg.businessRequirements.length+" BRs, "+reg.technicalClauses.length+" technical clause groups.");
