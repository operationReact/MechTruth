export const MAX_QUOTE_BYTES=5*1024*1024;
export type QuoteMime="application/pdf"|"image/png"|"image/jpeg";
export type QuoteDocument={id:string;name:string;mime:QuoteMime;size:number;source:"SAMPLE"|"LOCAL"};
export const sampleQuote:QuoteDocument={id:"sample-estimate",name:"sample-estimate.pdf",mime:"application/pdf",size:0,source:"SAMPLE"};
const DB="mt-demo-quote-files",STORE="documents";
async function openDB():Promise<IDBDatabase>{
 return new Promise((resolve,reject)=>{const req=indexedDB.open(DB,1);req.onupgradeneeded=()=>{if(!req.result.objectStoreNames.contains(STORE))req.result.createObjectStore(STORE)};req.onsuccess=()=>resolve(req.result);req.onerror=()=>reject(req.error);req.onblocked=()=>reject(new Error("Local document storage is blocked."))});
}
async function operation<T>(mode:IDBTransactionMode,run:(store:IDBObjectStore)=>IDBRequest<T>):Promise<T>{
 const db=await openDB();try{return await new Promise<T>((resolve,reject)=>{const tx=db.transaction(STORE,mode);const req=run(tx.objectStore(STORE));tx.oncomplete=()=>resolve(req.result);tx.onerror=()=>reject(tx.error||req.error);tx.onabort=()=>reject(tx.error||new Error("Local storage operation cancelled."))})}finally{db.close()}
}
export async function readQuote(id:string):Promise<Blob|undefined>{return operation("readonly",s=>s.get(id))}
export async function removeQuote(id:string){await operation("readwrite",s=>s.delete(id))}
export async function clearQuoteFiles(){await operation("readwrite",s=>s.clear())}
export async function validateQuote(file:File):Promise<QuoteMime>{
 if(file.size===0)throw new Error("The document is empty.");
 if(file.size>MAX_QUOTE_BYTES)throw new Error("The document exceeds the 5 MB demo limit.");
 const ext=file.name.toLowerCase().split(".").pop();
 const bytes=new Uint8Array(await file.slice(0,8).arrayBuffer());
 const png=[137,80,78,71,13,10,26,10].every((v,i)=>bytes[i]===v);
 const jpeg=bytes[0]===255&&bytes[1]===216&&bytes[2]===255;
 const pdf=String.fromCharCode(...bytes.slice(0,5))==="%PDF-";
 const mime:QuoteMime|undefined=ext==="pdf"&&pdf?"application/pdf":ext==="png"&&png?"image/png":(ext==="jpg"||ext==="jpeg")&&jpeg?"image/jpeg":undefined;
 if(!mime||file.type&&file.type!==mime&&file.type!=="application/octet-stream")throw new Error("Select a valid PDF, PNG or JPEG document.");
 return mime;
}
export async function saveQuote(file:File):Promise<QuoteDocument>{
 const mime=await validateQuote(file);
 const id=Array.from(crypto.getRandomValues(new Uint8Array(16)),v=>v.toString(16).padStart(2,"0")).join("");
 await operation("readwrite",s=>s.put(new Blob([file],{type:mime}),id));
 return {id,name:file.name,mime,size:file.size,source:"LOCAL"};
}
