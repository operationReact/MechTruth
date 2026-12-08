"use client";
import {useEffect,useRef,useState} from "react";
import {useDemo,quoteLines,money,total} from "../lib/demo";
import {QuoteDocument,readQuote,removeQuote,sampleQuote,saveQuote} from "../lib/quote-document";
import {Button,Field,Note,Row} from "./ui";

export function useLocalQuote(doc:QuoteDocument|null|undefined){
 const [loaded,setLoaded]=useState<{id:string;url:string;state:"ready"|"missing"}|null>(null);
 useEffect(()=>{
  if(!doc||doc.source==="SAMPLE")return;
  let live=true,url="";
  readQuote(doc.id).then(blob=>{
   if(!live)return;
   if(!blob){setLoaded({id:doc.id,url:"",state:"missing"});return}
   url=URL.createObjectURL(blob);setLoaded({id:doc.id,url,state:"ready"});
  }).catch(()=>{if(live)setLoaded({id:doc.id,url:"",state:"missing"})});
  return ()=>{live=false;if(url)URL.revokeObjectURL(url)};
 },[doc?.id,doc?.source]);
 return {state:!doc?"empty":doc.source==="SAMPLE"?"ready":loaded?.id===doc.id?loaded.state:"loading",url:doc?.source==="LOCAL"&&loaded?.id===doc.id?loaded.url:""};
}
export function QuotePreview({doc}:{doc:QuoteDocument}){
 const preview=useLocalQuote(doc);
 return <div className="stack">
  <Row title="Selected quote document" sub={doc.name} end={doc.source==="SAMPLE"?"Sample":Math.ceil(doc.size/1024)+" KB"}/>
  {doc.source==="SAMPLE"?<div className="mock-doc"><h3>Sample workshop estimate</h3>{quoteLines.map(x=><Row key={x.name} title={x.name} end={money(x.original)}/>)}<Row title="Original total" end={money(total.original)}/><small>Illustration only; no actual invoice.</small></div>:preview.state==="loading"?<p role="status">Loading local document…</p>:preview.state==="missing"?<Note tone="monitor">Local file unavailable. Select it again before proceeding.</Note>:<>{doc.mime==="application/pdf"?<><Note>PDF preview uses your device's PDF viewer. If unavailable, save the local copy and open it on your device.</Note><a className="button secondary" href={preview.url} target="_blank" rel="noopener noreferrer">Open PDF preview</a></>:<img src={preview.url} alt="Selected workshop quote preview" style={{display:"block",maxWidth:"100%",maxHeight:420,objectFit:"contain"}}/>}<a className="button secondary" href={preview.url} download={doc.name}>Save local copy</a></>}
 </div>
}
export function QuoteDocumentEditor(){
 const {state:s,set,ready}=useDemo();const doc=s.draft.quoteDocument;
 const [busy,setBusy]=useState(false),[error,setError]=useState("");
 const input=useRef<HTMLInputElement>(null),pending=useRef<File|null>(null),mounted=useRef(true),lock=useRef(false);
 useEffect(()=>{mounted.current=true;return()=>{mounted.current=false}},[]);
 const replace=(next:QuoteDocument|null)=>{
  set(current=>(current.draft.track==="audit"&&current.draft.bookingId===s.draft.bookingId&&current.draft.payment!=="success")?{draft:{...current.draft,quoteDocument:next,document:next?.name||"",issue:"Workshop quote audit",consent:false}}:{});
  if(doc?.source==="LOCAL"&&doc.id!==next?.id&&!s.bookings.some(b=>b.quoteDocument?.id===doc.id))void removeQuote(doc.id).catch(()=>{if(mounted.current)setError("Local file cleanup failed. Reset demo data to retry cleanup.")});
 };
 const choose=async(file:File)=>{
  if(lock.current||!ready||s.draft.payment==="success")return;
  lock.current=true;pending.current=file;setBusy(true);setError("");
  try{const next=await saveQuote(file);if(mounted.current){replace(next);pending.current=null}else await removeQuote(next.id)}
  catch(e){if(mounted.current)setError(e instanceof Error?e.message:"Could not save the local document. Retry.")}
  finally{lock.current=false;if(mounted.current)setBusy(false)}
 };
 const locked=busy||!ready||s.draft.payment==="success";
 return <section data-view="X03" aria-label="Workshop document management" className="stack">
  <h3>Workshop estimate</h3>
  <Note>Use fictional PDF, PNG or JPEG files only, up to 5 MB. File bytes stay in this browser; no upload, OCR or external processing.</Note>
  <Field label="Choose quote document"><input ref={input} type="file" accept=".pdf,.png,.jpg,.jpeg,application/pdf,image/png,image/jpeg" disabled={locked} onChange={e=>{const f=e.target.files?.[0];e.target.value="";if(f)void choose(f)}}/></Field>
  {busy&&<p role="status">Validating and saving local file…</p>}
  {error&&<><p role="alert">{error}</p><div className="button-row"><Button kind="secondary" disabled={locked} onClick={()=>input.current?.click()}>Choose another file</Button>{pending.current&&<Button kind="secondary" disabled={locked} onClick={()=>{if(pending.current)void choose(pending.current)}}>Retry selected file</Button>}</div></>}
  <div className="button-row"><Button kind="secondary" disabled={locked} onClick={()=>{pending.current=null;setError("");replace(sampleQuote)}}>Use sample estimate</Button>{doc&&<Button kind="quiet" disabled={locked} onClick={()=>{setError("");pending.current=null;replace(null)}}>Remove document</Button>}</div>
  {doc&&<QuotePreview doc={doc}/>}
 </section>
}
