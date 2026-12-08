"use client";
import {useEffect,useState} from "react";
import {diagnosticAllowed,gatewayAllowed} from "../lib/diagnostic-access";
import {useDemo,createBookingId} from "../lib/demo";
import {InspectionArchitecture,architectureLabels} from "../lib/inspection-matrix";
import {buildScan,canDiscover,moduleStateLabel,parseScan,parseSavedFaults,savedFault} from "../lib/ecu-discovery";
import {Button,Card,Field,Label,Note,Row} from "./ui";
export function EcuDiscovery({bookingId,era,locked}:{bookingId:string;era:InspectionArchitecture;locked:boolean}){
 const {state:s,set}=useDemo(),prefix=bookingId+":";
 const [selected,setSelected]=useState(""),[selectedCode,setSelectedCode]=useState("");
 const scan=parseScan(s.flags[prefix+"ecu:scan"]||"",era),history=parseSavedFaults(s.flags[prefix+"ecu:history"]||"",era);
 const [now,setNow]=useState(0);useEffect(()=>{setNow(Date.now());const id=setInterval(()=>setNow(Date.now()),1000);return()=>clearInterval(id)},[]);
 const device=s.flags[prefix+"device"]||"NOT_STARTED",allowed=!locked&&diagnosticAllowed(s.flags,prefix,era);
 const protectedAllowed=gatewayAllowed(s.flags,prefix,now||Date.now());
 const selectedModule=scan?.modules.find(x=>x.id===selected)||scan?.modules[0];
 const module=selectedModule?.id==="srs"&&!protectedAllowed?{...selectedModule,state:"UNAVAILABLE" as const,reason:"Sample protected module; authorization not established",faults:[]}:selectedModule;
 const fault=module?.faults.find(x=>x.code===selectedCode)||module?.faults[0];
 const already=!!scan&&!!module&&!!fault&&history.some(x=>x.scanId===scan.id&&x.moduleId===module.id&&x.fault.code===fault.code);
 const discover=()=>{
  const id=createBookingId(),at=new Date().toISOString();
  set(current=>diagnosticAllowed(current.flags,prefix,era)&&(current.flags[prefix+"era"]||era)===era?{flags:{...current.flags,[prefix+"ecu:scan"]:JSON.stringify(buildScan(era,id,at,gatewayAllowed(current.flags,prefix)))}}:{});
  setSelected("");setSelectedCode("");
 };
 const preserve=()=>{
  if(!scan||!module||!fault||!allowed||already)return;
  const record=savedFault(scan,module.id,fault.code,new Date().toISOString());if(!record)return;
  set(current=>{
   if(!diagnosticAllowed(current.flags,prefix,era)||(module.id==="srs"&&!gatewayAllowed(current.flags,prefix))||current.flags[prefix+"ecu:scan"]!==JSON.stringify(scan))return {};
   const old=parseSavedFaults(current.flags[prefix+"ecu:history"]||"",era);
   if(old.some(x=>x.scanId===record.scanId&&x.moduleId===record.moduleId&&x.fault.code===record.fault.code))return {};
   return {flags:{...current.flags,[prefix+"ecu:history"]:JSON.stringify([...old,record])}};
  });
 };
 return <section data-view="X07" aria-label="ECU module discovery" className="stack">
  <h2>ECU module discovery</h2><Note>Fictional read-only scan. No actual vehicle connection, licensed OEM access, code clearing or command execution.</Note>
  <Row title="Vehicle architecture" sub={architectureLabels[era]}/><Row title="Adapter state" end={<Label>{device}</Label>}/>
  {era==="Mechanical"?<Note tone="monitor">ECU discovery is not applicable to this mechanical template. Use analog inspection.</Note>:!allowed?<Note tone="monitor">{locked?"Report review locks new diagnostic records.":"Connect the sample adapter in Diagnostic connection before scanning."} Previously saved records are historical only.</Note>:null}
  <Button disabled={!allowed} onClick={discover}>Discover sample ECU modules</Button>
  {scan&&<div className="stack">
   <Row title="Scan provenance" sub="Synthetic fixture · not an OEM or vehicle record"/><Row title="Sample capture timestamp" sub={scan.capturedAt}/>
   <Row title="Module coverage" sub={scan.modules.filter(m=>m.state==="AVAILABLE"&&(m.id!=="srs"||protectedAllowed)).length+" sample readable / "+scan.modules.length+" considered"}/>
   <Field label="Discovered module"><select aria-label="Discovered module" value={module?.id||""} onChange={e=>{setSelected(e.target.value);setSelectedCode("")}}>{scan.modules.map(m=><option value={m.id} key={m.id}>{m.name}</option>)}</select></Field>
   {module&&<><Row title={module.name} sub={module.reason} end={<Label>{moduleStateLabel[module.state]}</Label>}/>
    {module.state!=="AVAILABLE"?<Note tone="monitor">No diagnostic result available. This is not evidence that the module is fault-free.</Note>:module.faults.length===0?<Note>No fault codes in this sample response. Real fault status is unknown.</Note>:<>
     <Field label="Fault code"><select aria-label="Fault code" value={fault?.code||""} onChange={e=>setSelectedCode(e.target.value)}>{module.faults.map(f=><option key={f.code}>{f.code}</option>)}</select></Field>
     {fault&&<div className="stack"><Row title={fault.code} sub={fault.description} end={<Label>{fault.status}</Label>}/><h3>Freeze-frame detail</h3>{fault.frame.length?fault.frame.map(r=><Row key={r.label} title={r.label} end={<span>{r.value+" "+r.unit}</span>}/>):<Note>No freeze-frame data in this sample response.</Note>}<Note>A code or sample reading alone cannot establish root cause or justify component or assembly replacement.</Note><Button disabled={!allowed||already} onClick={preserve}>{already?"Sample record saved":"Save sample fault record"}</Button></div>}
    </>}
   </>}
  </div>}
  <h3>Saved fault records</h3>{history.length?history.map(r=><Card key={r.scanId+":"+r.moduleId+":"+r.fault.code}><Row title={r.moduleName+" · "+r.fault.code} sub={r.capturedAt}/><Row title="Record source" sub={"Synthetic fixture · saved "+r.savedAt}/>{r.fault.frame.length?r.fault.frame.map(x=><Row key={x.label} title={x.label} end={<span>{x.value+" "+x.unit}</span>}/>):<Note>Freeze-frame unavailable.</Note>}</Card>):<p>No sample fault records saved.</p>}
 </section>
}
