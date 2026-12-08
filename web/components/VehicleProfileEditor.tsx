"use client";
import {useEffect,useRef,useState} from "react";
import {useDemo,createBookingId,Vehicle,vehicles} from "../lib/demo";
import {architecture,blankProfile,fixtureProfile,kitLabels,normalizedDemoRegistration,powertrains,profileValid,ProfileInput,Powertrain} from "../lib/vehicle-profile";
import {Button,Field,Note,Row} from "./ui";
export function VehicleProfileEditor({context,onSaved}:{context:"garage"|"intake";onSaved?:(id:string)=>void}){
 const {state:s,set,ready}=useDemo();
 const p=context==="garage"?s.garageProfile:s.draft.vehicleProfile;
 const [error,setError]=useState("");
 const timer=useRef<ReturnType<typeof setTimeout>|null>(null),locked=useRef(false);
 useEffect(()=>()=>{if(timer.current)clearTimeout(timer.current)},[]);
 const update=(changes:Partial<ProfileInput>)=>set(current=>context==="garage"?{garageProfile:{...current.garageProfile,...changes}}:{draft:{...current.draft,vehicleProfile:{...current.draft.vehicleProfile,...changes},consent:false}});
 const edit=(changes:Partial<ProfileInput>)=>{setError("");update({...changes,fixtureId:"",lookup:"idle",open:true})};
 const lookup=(timeout=false)=>{
  if(!ready||p.lookup==="loading")return;
  const registration=normalizedDemoRegistration(p.registration);
  if(!/^DEMO\d{3}$/.test(registration)){setError("Use a fictional registration such as DEMO-012, DEMO-028 or DEMO-033.");return}
  setError("");update({open:true,lookup:"loading",fixtureId:""});
  timer.current=setTimeout(()=>{
   const fixture=vehicles.find(v=>normalizedDemoRegistration(v.plate)===registration);
   if(timeout){update({lookup:"timeout"});return}
   if(!fixture){update({lookup:"not-found"});return}
   update({...fixtureProfile(fixture),lookup:"found"});
  },250);
 };
 const save=()=>{
  if(!ready||locked.current||!profileValid(p)||p.lookup==="loading"){setError("Complete make, model, valid year, variant and powertrain.");return}
  locked.current=true;
  const kind=context==="intake"&&s.draft.track==="ppi"?"PROSPECT":"OWNED";
  const matched=s.vehicles.find(v=>v.id===p.fixtureId&&v.kind===kind);
  const id=matched?.id||"car-local-"+createBookingId().slice(3);
  const powertrain=p.powertrain as Powertrain,year=Number(p.year);
  const vehicle:Vehicle=matched||{id,name:p.make.trim()+" "+p.model.trim(),make:p.make.trim(),model:p.model.trim(),year,trim:p.trim.trim(),era:architecture(year,powertrain)==="Mechanical"?"Mechanical":powertrain,powertrain,plate:p.fixtureId?p.registration.trim().toUpperCase():"DEMO · MANUAL",kind,verified:false,source:p.fixtureId?"MOCK_LOOKUP":"MANUAL"};
  set(current=>({vehicles:current.vehicles.some(v=>v.id===id)?current.vehicles:[...current.vehicles,vehicle],...(context==="garage"?{selected:id,garageProfile:blankProfile()}:{...(kind==="OWNED"?{selected:id}:{}),draft:{...current.draft,vehicleId:id,vehicleProfile:blankProfile(),consent:false,sellerConsent:false}})}));
  setError("");onSaved?.(id);locked.current=false;
 };
 return <section data-view="X02" aria-label="Vehicle profiling" className="stack">
  {context==="intake"&&!p.open?<Button kind="secondary" disabled={!ready} onClick={()=>update({open:true,lookup:"idle"})}>Look up or add a vehicle</Button>:<>
   <h3>Smart vehicle profiling</h3><Note>Sample registration lookup only. Use fictional details. No Vahan connection or ownership verification.</Note>
   <Field label="Demo registration"><input value={p.registration} maxLength={16} disabled={p.lookup==="loading"} onChange={e=>{setError("");update({registration:e.target.value,lookup:"idle",fixtureId:""})}} placeholder="DEMO-012"/></Field>
   <div className="button-row"><Button disabled={!ready||p.lookup==="loading"} onClick={()=>lookup()}>Simulate lookup</Button><Button kind="secondary" disabled={!ready||p.lookup==="loading"} onClick={()=>lookup(true)}>Simulate lookup timeout</Button><Button kind="secondary" disabled={p.lookup==="loading"} onClick={()=>update({open:true,lookup:"idle",fixtureId:""})}>Manual fallback</Button></div>
   {p.lookup==="loading"&&<p role="status">Looking up sample vehicle…</p>}
   {p.lookup==="found"&&<Note tone="clear">Sample profile found. Review the details before saving.</Note>}
   {p.lookup==="timeout"&&<Note tone="monitor">Lookup timed out. Your manual inputs have been retained. Retry or continue manually.</Note>}
   {p.lookup==="not-found"&&<Note tone="monitor">No matching sample registration. Continue manually or retry.</Note>}
   <div className="two-grid">
    <Field label="Make"><input value={p.make} maxLength={50} disabled={p.lookup==="loading"} onChange={e=>edit({make:e.target.value})} placeholder="e.g. Hyundai"/></Field>
    <Field label="Model"><input value={p.model} maxLength={50} disabled={p.lookup==="loading"} onChange={e=>edit({model:e.target.value})} placeholder="e.g. Creta"/></Field>
    <Field label="Model year"><input type="number" min="1900" max={new Date().getFullYear()+1} value={p.year} disabled={p.lookup==="loading"} onChange={e=>edit({year:e.target.value})} placeholder="2022"/></Field>
    <Field label="Variant"><input value={p.trim} maxLength={50} disabled={p.lookup==="loading"} onChange={e=>edit({trim:e.target.value})} placeholder="e.g. SX"/></Field>
   </div>
   <Field label="Powertrain"><select aria-label="Powertrain" value={p.powertrain} disabled={p.lookup==="loading"} onChange={e=>edit({powertrain:e.target.value as Powertrain})}><option value="">Choose powertrain</option>{powertrains.map(x=><option key={x}>{x}</option>)}</select></Field>
   {profileValid(p)&&<Row title="Required diagnostic kit" sub={kitLabels[architecture(Number(p.year),p.powertrain)]}/>}
   {error&&<p role="alert">{error}</p>}
   <div className="button-row"><Button disabled={!ready||p.lookup==="loading"||!profileValid(p)} onClick={save}>Save vehicle profile</Button>{context==="intake"&&<Button kind="secondary" disabled={p.lookup==="loading"} onClick={()=>{setError("");update({open:false})}}>Use existing vehicle</Button>}</div>
   <p className="fine-print">Manual profiles are unverified and not OEM catalogue matches. Kit selection is a preliminary mock rule, not authorization for high-voltage work.</p>
  </>}
 </section>
}
