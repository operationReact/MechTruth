import {test,expect,Page} from "@playwright/test";
import {url} from "../lib/screens";
async function draft(page:Page){return page.evaluate(()=>JSON.parse(localStorage.getItem("mt-demo-v1")!).draft)}
const preview=(page:Page)=>page.locator('[data-view="X05"]');
test("FR-1-AC07-P: WhatsApp preview carries fault intent, urgency and booking ID through auth and reload",async({page})=>{
 await page.goto(url("C01"));
 await page.getByRole("link",{name:"Try WhatsApp booking preview"}).click();
 await preview(page).getByRole("button",{name:"1. Diagnose a car problem"}).click();
 await preview(page).getByLabel("Booking urgency").selectOption("EXPRESS");
 await page.reload();
 await expect(preview(page).getByLabel("Booking urgency")).toHaveValue("EXPRESS");
 await preview(page).getByRole("button",{name:"Continue to booking",exact:true}).click();
 await expect(page).toHaveURL(url("C06"));
 await expect(page.getByRole("combobox",{name:"Urgency",exact:true})).toHaveValue("EXPRESS");
 await expect.poll(async()=>{const d=await draft(page);return [d.track,d.channel,d.urgency,!!d.bookingId]}).toEqual(["fault","WHATSAPP_DEMO","EXPRESS",true]);
 const id=(await draft(page)).bookingId;
 await page.getByRole("button",{name:"AC not cooling"}).click();
 await page.goto(url("W04"));
 await preview(page).getByRole("button",{name:"Continue existing WhatsApp booking"}).click();
 await expect(page.getByLabel("Describe the symptoms")).toHaveValue("AC not cooling");
 await expect.poll(async()=>(await draft(page)).bookingId).toBe(id);
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await page.getByRole("button",{name:"Continue to customer"}).click();
 await expect(page.getByRole("heading",{name:"Service location"})).toBeVisible();
 await page.reload();
 await expect.poll(async()=>{const d=await draft(page);return [d.bookingId,d.channel,d.urgency,d.issue]}).toEqual([id,"WHATSAPP_DEMO","EXPRESS","AC not cooling"]);
});
test("FR-1-AC07-N: invalid reply, missing urgency and replacement guard; switching tracks clears incompatible intake",async({page})=>{
 await page.goto(url("W04"));
 const p=preview(page);
 await p.getByLabel("Simulated reply").fill("9");
 await p.getByRole("button",{name:"Send simulated reply"}).click();
 await expect(p.getByRole("alert")).toHaveText("Reply with 1, 2 or 3 to choose a service.");
 await expect(p.getByRole("button",{name:"Continue to booking",exact:true})).toHaveCount(0);
 await p.getByLabel("Simulated reply").fill("2");
 await p.getByRole("button",{name:"Send simulated reply"}).click();
 await expect(p.getByRole("button",{name:"Continue to booking",exact:true})).toBeDisabled();
 await p.getByLabel("Booking urgency").selectOption("STANDARD");
 await p.getByRole("button",{name:"Continue to booking",exact:true}).click();
 await expect(page).toHaveURL(url("C07"));
 await page.getByRole("button",{name:"Use sample estimate"}).click();
 await expect(page.getByText("sample-estimate.pdf",{exact:true})).toBeVisible();
 await page.goto(url("W04"));
 await p.getByRole("button",{name:"3. Inspect a used car — PPI"}).click();
 await p.getByLabel("Booking urgency").selectOption("EXPRESS");
 await expect(p.getByRole("button",{name:"Continue to booking",exact:true})).toBeDisabled();
 await p.getByLabel("Start a new request and replace the unfinished booking draft.").check();
 await p.getByRole("button",{name:"Continue to booking",exact:true}).click();
 await expect(page).toHaveURL(url("C08"));
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true})).toHaveValue("SELLER");
 await expect.poll(async()=>{const d=await draft(page);return [d.track,d.channel,d.urgency,d.document,d.sellerConsent]}).toEqual(["ppi","WHATSAPP_DEMO","EXPRESS","",false]);
});
test("X05: local-only, mobile and desktop theme evidence",async({page})=>{
 const external:string[]=[];page.on("request",r=>{if(!r.url().startsWith("http://127.0.0.1:4173")&&!r.url().startsWith("data:")&&!r.url().startsWith("blob:"))external.push(r.url())});
 await page.goto(url("W04"));
 const p=preview(page);await p.getByRole("button",{name:"1. Diagnose a car problem"}).click();
 await p.getByLabel("Booking urgency").selectOption("STANDARD");
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/X05-"+width+"-"+theme+".png",fullPage:true});
  }
 }
 expect(external).toEqual([]);
});