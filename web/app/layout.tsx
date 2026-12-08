import type { Metadata } from "next";
import "./globals.css";
import { DemoProvider } from "../lib/demo";
export const metadata: Metadata = { title: "MechTruth | Automotive intelligence", description:"Independent automotive intelligence — interactive synthetic-data prototype", robots:{index:false,follow:false} };
const bootstrap = "(function(){try{var p=localStorage.getItem('mt-theme')||'system';document.documentElement.dataset.theme=p==='system'?(matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light'):p;}catch(e){}})()";
export default function RootLayout({children}:{children:React.ReactNode}) {
 return <html lang="en" suppressHydrationWarning><head><script dangerouslySetInnerHTML={{__html:bootstrap}} /></head><body><DemoProvider>{children}</DemoProvider></body></html>;
}
