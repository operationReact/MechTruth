import { implemented,pathsFor,resolve } from "../../lib/screens";
import { notFound } from "next/navigation";
import { WebApp } from "../../components/WebApp";
export const dynamicParams=false;
export function generateStaticParams(){return [...new Set(implemented.flatMap(pathsFor))].map(p=>({route:p.split("/").filter(Boolean)}));}
export default async function Page({params}:{params:Promise<{route?:string[]}>}){
 const {route}=await params;
 const match=resolve("/"+(route??[]).join("/"));
 if(!match || !implemented.some(s=>s.id===match.screen.id))notFound();
 return <WebApp id={match.screen.id} params={match.params}/>;
}
