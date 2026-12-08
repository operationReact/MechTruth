// Local fictional policy; no provider tokens, licenses, or hardware commands.
export type GatewayState="NOT_REQUESTED"|"PENDING"|"GRANTED"|"DENIED"|"EXPIRED";
export type Gateway={state:GatewayState;issuedAt:string;expiresAt:string;source:"SYNTHETIC_FIXTURE"};
export const gatewayStates:GatewayState[]=["NOT_REQUESTED","PENDING","GRANTED","DENIED","EXPIRED"];
export function gatewayState(raw:string,now=Date.now()):GatewayState{
 try{const g=JSON.parse(raw) as Gateway;if(g.source!=="SYNTHETIC_FIXTURE"||!gatewayStates.includes(g.state))return "NOT_REQUESTED";
 if(g.state==="GRANTED"&&(!Number.isFinite(Date.parse(g.expiresAt))||Date.parse(g.expiresAt)<=now))return "EXPIRED";return g.state}catch{return "NOT_REQUESTED"}
}
export function createGateway(state:GatewayState,now:number):Gateway{return {state,issuedAt:new Date(now).toISOString(),expiresAt:new Date(now+(state==="GRANTED"?15*60*1000:0)).toISOString(),source:"SYNTHETIC_FIXTURE"}}
export function credentialActive(flags:Record<string,string>){return !flags["advisor-01:credential"]||flags["advisor-01:credential"]==="SAMPLE_ACTIVE"}
export function gatewayAllowed(flags:Record<string,string>,prefix:string,now=Date.now()){return credentialActive(flags)&&gatewayState(flags[prefix+"gateway:authorization"]||"",now)==="GRANTED"}
export function diagnosticAllowed(flags:Record<string,string>,prefix:string,era:string){return era!=="Mechanical"&&flags[prefix+"device"]==="SIMULATED_CONNECTED"&&credentialActive(flags)&&!["REVIEW_PENDING","APPROVED"].includes(flags[prefix+"report"]||"")}
