"use client";
import {useEffect,useState} from "react";
import {useDemo} from "../lib/demo";
import {createGateway,credentialActive,diagnosticAllowed,gatewayState,GatewayState} from "../lib/diagnostic-access";
import {Button,Label,Note,Row} from "./ui";
export function GatewayPreview({bookingId,era,locked}:{bookingId:string;era:string;locked:boolean}){
 const {state:s,set}=useDemo(),prefix=bookingId+":";
 const [now,setNow]=useState(0);
 useEffect(()=>{setNow(Date.now());const id=setInterval(()=>setNow(Date.now()),1000);return()=>clearInterval(id)},[]);
 const state=gatewayState(s.flags[prefix+"gateway:authorization"]||"",now||Date.now());
 const active=credentialActive(s.flags),allowed=!locked&&diagnosticAllowed(s.flags,prefix,era);
 const change=(next:GatewayState)=>{
  const at=Date.now(),record=createGateway(next,at);
  set(current=>{
   if(!diagnosticAllowed(current.flags,prefix,era))return {};
   const currentState=gatewayState(current.flags[prefix+"gateway:authorization"]||"",at);
   if((next==="GRANTED"||next==="DENIED")&&currentState!=="PENDING")return {};
   if(next==="EXPIRED"&&currentState!=="GRANTED")return {};
   const flags={...current.flags,[prefix+"gateway:authorization"]:JSON.stringify(record)};
   // Force rediscovery when capability changes; prior saved records stay historical.
   delete flags[prefix+"ecu:scan"];
   return {flags};
  });
 };
 return <section data-view="X09" aria-label="OEM gateway authorization preview" className="stack">
  <h2>OEM gateway authorization</h2><Note>Local permission simulation only. No actual credentials, OEM license, secure gateway bypass or vehicle commands.</Note>
  <Row title="Advocate credential" end={<Label>{active?"Sample active":"Expired / unavailable"}</Label>}/>
  <Row title="Gateway state" end={<Label>{state}</Label>}/>
  <Row title="Protected module scope" sub={state==="GRANTED"&&allowed?"Sample SRS read preview only":"Protected reads unavailable"}/>
  <Row title="High-voltage BMS access" end="Not authorized"/>
  {!active&&<Note tone="monitor">Staff credential expired. All new diagnostic reads and snapshots are blocked until operations restores the sample credential.</Note>}
  {!allowed&&active&&<Note tone="monitor">Connect compatible sample equipment and ensure the report is not locked before requesting access.</Note>}
  <div className="button-row">
   <Button disabled={!allowed||state==="PENDING"||state==="GRANTED"} onClick={()=>change("PENDING")}>Request sample authorization</Button>
   <Button kind="secondary" disabled={!allowed||state!=="PENDING"} onClick={()=>change("GRANTED")}>Simulate grant</Button>
   <Button kind="secondary" disabled={!allowed||state!=="PENDING"} onClick={()=>change("DENIED")}>Simulate denial</Button>
   <Button kind="secondary" disabled={!allowed||state!=="GRANTED"} onClick={()=>change("EXPIRED")}>Simulate gateway expiry</Button>
  </div>
  <Note>Sample grants expire after 15 minutes. A grant does not certify real module support or permit active tests. Basic unprotected sample reads are separate from protected access.</Note>
 </section>
}
