"use client";
import {useRef,useState} from "react";
import {useRouter} from "next/navigation";
import {useDemo,Track,Urgency,tracks,urgencyLabel} from "../lib/demo";
import {url} from "../lib/screens";
import {Button,Card,Field,Note,Row} from "./ui";
const choices=[{reply:"1",track:"fault",label:"Diagnose a car problem"},{reply:"2",track:"audit",label:"Audit a workshop quote"},{reply:"3",track:"ppi",label:"Inspect a used car — PPI"}] as const;
const routes:Record<Track,string>={fault:"C06",audit:"C07",ppi:"C08"};
export function WhatsAppIntake(){
 const {state:s,set,start,ready}=useDemo();
 const router=useRouter(),lock=useRef(false);
 const [error,setError]=useState(""),[confirmReplace,setConfirmReplace]=useState(false);
 const p=s.whatsappPreview,d=s.draft;
 const active=!!d.bookingId&&d.payment!=="success";
 const canResume=active&&d.channel==="WHATSAPP_DEMO";
 const same=canResume&&d.track===p.track&&d.urgency===p.urgency;
 const update=(changes:Partial<typeof p>)=>{setConfirmReplace(false);setError("");set(current=>({whatsappPreview:{...current.whatsappPreview,...changes}}))};
 const choose=(reply:string)=>{
  const choice=choices.find(c=>c.reply===reply.trim());
  if(!choice){set(current=>({whatsappPreview:{...current.whatsappPreview,track:null,urgency:null}}));setError("Reply with 1, 2 or 3 to choose a service.");setConfirmReplace(false);return}
  update({reply:choice.reply,track:choice.track,urgency:p.track===choice.track?p.urgency:null});
 };
 const handoff=()=>{
  if(!ready||lock.current||!p.track||!p.urgency||(!same&&active&&!confirmReplace))return;
  lock.current=true;
  if(!same)start(p.track,{channel:"WHATSAPP_DEMO",urgency:p.urgency});
  router.push(url(routes[p.track]));
 };
 return <Card><section className="stack" data-view="X05" aria-label="WhatsApp quick booking preview">
  <h2>WhatsApp quick booking preview</h2>
  <Note>This is a local simulation, not a connected WhatsApp account. No messages, phone numbers or external requests are sent.</Note>
  <div className="note"><div><strong>Welcome to MechTruth — Your Independent Car Advocate</strong><p>How can we protect you today? Reply with 1, 2 or 3.</p></div></div>
  <div className="stack">{choices.map(c=><button key={c.reply} type="button" className={"chip "+(p.track===c.track?"selected":"")} aria-pressed={p.track===c.track} disabled={!ready} onClick={()=>choose(c.reply)}>{c.reply}. {c.label}</button>)}</div>
  <form onSubmit={e=>{e.preventDefault();choose(p.reply)}}>
   <Field label="Simulated reply"><input inputMode="numeric" maxLength={12} value={p.reply} disabled={!ready} onChange={e=>update({reply:e.target.value,track:null,urgency:null})} placeholder="1, 2 or 3"/></Field>
   <Button type="submit" kind="secondary" disabled={!ready||!p.reply.trim()}>Send simulated reply</Button>
  </form>
  {error&&<p role="alert">{error}</p>}
  {p.track&&<><Row title="Selected service" sub={tracks[p.track].title}/>
   <Field label="Booking urgency"><select aria-label="Booking urgency" value={p.urgency||""} onChange={e=>update({urgency:(e.target.value||null) as Urgency|null})}><option value="">Choose urgency</option>{Object.entries(urgencyLabel).map(([value,label])=><option key={value} value={value}>{label}</option>)}</select></Field>
   {p.urgency==="EXPRESS"&&<Note>Same-day priority requested; availability is not guaranteed.</Note>}
   {active&&!same&&<label className="checkbox-row"><input type="checkbox" checked={confirmReplace} onChange={e=>setConfirmReplace(e.target.checked)}/>Start a new request and replace the unfinished booking draft.</label>}
   <Button disabled={!ready||!p.urgency||(!same&&active&&!confirmReplace)} onClick={handoff}>{same?"Continue existing WhatsApp booking":"Continue to booking"}</Button>
  </>}
  {canResume&&!same&&<Button kind="secondary" onClick={()=>router.push(url(routes[d.track]))}>Resume previous WhatsApp booking</Button>}
  <p className="fine-print">The selected track and urgency are carried into the existing MechTruth booking workflow. Authentication and service-specific validation still apply.</p>
 </section></Card>
}
