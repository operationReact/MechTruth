"use client";
import {useState} from "react";
import {useDemo,createBookingId} from "../lib/demo";
import type {InspectionArchitecture} from "../lib/inspection-matrix";
import {canDiscover,parseScan} from "../lib/ecu-discovery";
import {availableTrends,activePreview,buildSnapshot,readSnapshots,segments,Trend} from "../lib/telemetry-preview";
import {Button,Card,Field,Label,Note,Row} from "./ui";
function TrendChart({trend}:{trend:Trend}){
 const values=trend.points.flatMap(p=>[p.actual,p.target]).filter((v):v is number=>v!==null&&Number.isFinite(v));
 if(!values.length)return <Note>No sample readings available.</Note>;
 const min=Math.min(...values),max=Math.max(...values),padding=(max-min||1)*.15,low=min-padding,high=max+padding;
 const x=(t:number)=>46+t/Math.max(1,...trend.points.map(p=>p.second))*276;
 const y=(v:number)=>145-(v-low)/(high-low)*117;
 return <div className="stack">
  <svg viewBox="0 0 340 178" role="img" aria-label={trend.label+" synthetic trend chart"} style={{width:"100%",maxWidth:520,height:"auto"}}>
   {[0,1,2,3].map(i=>{const v=low+(high-low)*i/3;return <g key={i}><line x1="46" x2="322" y1={y(v)} y2={y(v)} stroke="var(--muted)" strokeOpacity=".3"/><text x="40" y={y(v)+3} textAnchor="end" fill="currentColor" fontSize="9">{Number(v.toFixed(1))}</text></g>})}
   {trend.points.map(p=><text key={p.second} x={x(p.second)} y="161" textAnchor="middle" fill="currentColor" fontSize="9">{p.second}s</text>)}
   {(["target","actual"] as const).map(field=>segments(trend.points,field).map((run,i)=><g key={field+i}><polyline fill="none" stroke={field==="actual"?"#159b88":"#c58b29"} strokeWidth="2" strokeDasharray={field==="target"?"5 3":undefined} points={run.map(p=>x(p.second)+","+y(p[field]!)).join(" ")}/>{run.map(p=><circle key={p.second} cx={x(p.second)} cy={y(p[field]!)} r="2.4" fill={field==="actual"?"#159b88":"#c58b29"}/>)}</g>))}
  </svg>
  <small>Actual sample (solid) · illustrative target (dashed) · gaps mean unavailable, not zero. Unit: {trend.unit}.</small>
  <details><summary>View sample data table</summary><div className="table-wrap"><table><thead><tr><th>Time</th><th>Actual ({trend.unit})</th><th>Target ({trend.unit})</th></tr></thead><tbody>{trend.points.map(p=><tr key={p.second}><td>{p.second}s</td><td>{p.actual??"Unavailable"}</td><td>{p.target??"Unavailable"}</td></tr>)}</tbody></table></div></details>
 </div>
}
export function TelemetryPreview({bookingId,era,locked}:{bookingId:string;era:InspectionArchitecture;locked:boolean}){
 const {state:s,set}=useDemo(),prefix=bookingId+":";
 const scan=parseScan(s.flags[prefix+"ecu:scan"]||"",era);
 const device=s.flags[prefix+"device"]||"NOT_STARTED",allowed=canDiscover(era,device,locked);
 const trends=availableTrends(scan),history=readSnapshots(s.flags[prefix+"telemetry:history"]||"",era);
 const [selected,setSelected]=useState(""),[moduleId,setModuleId]=useState(""),[preview,setPreview]=useState(false);
 const trend=trends.find(x=>x.id===selected)||trends[0],module=scan?.modules.find(m=>m.id===moduleId)||scan?.modules[0];
 const duplicate=!!scan&&!!trend&&history.some(h=>h.scanId===scan.id&&h.trend.id===trend.id);
 const save=()=>{
  if(!scan||!trend||!allowed||duplicate)return;
  const record=buildSnapshot(scan,trend.id,createBookingId(),new Date().toISOString());if(!record)return;
  set(current=>{
   if(!canDiscover(era,current.flags[prefix+"device"]||"",["REVIEW_PENDING","APPROVED"].includes(current.flags[prefix+"report"]))||current.flags[prefix+"ecu:scan"]!==JSON.stringify(scan))return {};
   const old=readSnapshots(current.flags[prefix+"telemetry:history"]||"",era);
   if(old.some(h=>h.scanId===record.scanId&&h.trend.id===record.trend.id))return {};
   return {flags:{...current.flags,[prefix+"telemetry:history"]:JSON.stringify([...old,record])}};
  });
 };
 return <section data-view="X08" aria-label="Telemetry trend preview" className="stack">
  <h2>Telemetry trends</h2><Note>All readings and targets are synthetic examples, not actual vehicle data or OEM limits. No hardware commands are sent.</Note>
  {!scan?<Note>Discover sample ECU modules first.</Note>:!trends.length?<Note>No sample parameters available for these modules.</Note>:<>
   <Field label="Telemetry parameter"><select aria-label="Telemetry parameter" value={trend?.id||""} onChange={e=>setSelected(e.target.value)}>{trends.map(t=><option key={t.id} value={t.id}>{t.label}</option>)}</select></Field>
   {!allowed&&<Note tone="monitor">Historical preview only. Connection or review state blocks new snapshots.</Note>}
   {trend&&<><Row title="Sample source" sub="Synthetic fixture · not OEM data"/><Row title="Scan timestamp" sub={scan.capturedAt}/><TrendChart trend={trend}/><Button disabled={!allowed||duplicate} onClick={save}>{duplicate?"Trend snapshot saved":"Save sample trend snapshot"}</Button></>}
  </>}
  <h3>Saved telemetry snapshots</h3>{history.length?history.map(h=><Card key={h.id}><Row title={h.trend.label} sub={h.capturedAt}/><small>Synthetic fixture · {h.trend.unit}</small><details><summary>View historical trend</summary><TrendChart trend={h.trend}/></details></Card>):<p>No saved trend snapshots.</p>}
  <h3>Active-test preview</h3><Note tone="monitor">Real active tests are disabled. Licensed OEM authorization, equipment capability and approved safety checks are required before any command execution.</Note>
  {scan&&<><Field label="Active-test module"><select aria-label="Active-test module" value={module?.id||""} onChange={e=>{setModuleId(e.target.value);setPreview(false)}}>{scan.modules.map(m=><option key={m.id} value={m.id}>{m.name}</option>)}</select></Field>
   <Row title="Preview availability" end={<Label>{activePreview(scan,module?.id||"")==="FIXTURE_PREVIEW"?"Sample preview available":"Unavailable"}</Label>}/>
   <Button kind="secondary" disabled={!allowed||activePreview(scan,module?.id||"")!=="FIXTURE_PREVIEW"} onClick={()=>setPreview(true)}>View sample active-test requirements</Button>
   {preview&&allowed&&activePreview(scan,module?.id||"")==="FIXTURE_PREVIEW"&&<Note>Illustrative requirements: supported module, valid licensed authorization, verified equipment and approved safety policy. No command or test result has been generated.</Note>}
  </>}
  <Button disabled>Execute active test (disabled)</Button>
 </section>
}
