import {test,expect,Page} from "@playwright/test";
import {implemented,pathsFor,url} from "../lib/screens";
async function signIn(page:Page,org="fleet-a"){await page.goto(url("F01"));await page.getByLabel("Demo organization").selectOption(org);await page.getByRole("checkbox").check();await page.getByRole("button",{name:"Enter fleet workspace"}).click();await expect(page.getByRole("heading",{name:"Fleet overview"})).toBeVisible();}
test("all eight fleet templates across themes and viewports",async({page})=>{
 test.setTimeout(120000);await signIn(page);
 const external:string[]=[];page.on("request",r=>{if(!r.url().startsWith("http://127.0.0.1:4173")&&!r.url().startsWith("data:"))external.push(r.url())});
 for(const [width,height,device] of [[1440,900,"desktop"],[390,844,"mobile"]] as const){await page.setViewportSize({width,height});for(const theme of ["light","dark"]){for(const s of implemented.filter(x=>x.id.startsWith("F"))){await page.goto(pathsFor(s)[0]);await page.getByLabel("Appearance").selectOption(theme);await expect(page.locator("html")).toHaveAttribute("data-theme",theme);await expect(page.locator("main h1")).toBeVisible();expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();await page.screenshot({path:"test-results/fleet/"+s.id+"-"+theme+"-"+device+".png",fullPage:true});}}}expect(external).toEqual([]);
});
test("tenant scope, invoice mapping, duplicate guard and claim decision",async({page})=>{
 await signIn(page);
 await page.goto(url("F03",{vehicleId:"fleet-car-03"}));await expect(page.getByText("Record unavailable",{exact:true})).toBeVisible();
 await page.goto(url("F06",{auditId:"audit-02"}));await expect(page.getByText("Record unavailable",{exact:true})).toBeVisible();
 await page.goto(url("F04"));await page.getByLabel("Map sample vehicle").selectOption("fleet-car-01");await expect(page.getByRole("button",{name:"Submit sample batch"})).toBeDisabled();
 await page.getByLabel("Map sample vehicle").selectOption("fleet-car-02");await page.getByRole("button",{name:"Submit sample batch"}).click();await expect(page.getByText(/Duplicate submission blocked/)).toBeVisible();
 await page.goto(url("F06",{auditId:"audit-03"}));await expect(page.getByRole("button",{name:"Review sample reimbursement"})).toBeDisabled();
 await page.goto(url("F07"));await page.getByRole("button",{name:"Select DEMO-INV-A01"}).click();await page.getByLabel("Claim decision reason").fill("Synthetic reviewed amount");await page.getByRole("button",{name:"Approve sample claim"}).click();await expect(page.getByRole("button",{name:"Select DEMO-INV-A01"})).toBeDisabled();
 await page.goto(url("F08"));await page.getByRole("button",{name:"Sign out fleet demo"}).click();await signIn(page,"fleet-b");
 await page.goto(url("F06",{auditId:"audit-01"}));await expect(page.getByText("Record unavailable",{exact:true})).toBeVisible();
 await page.goto(url("F07"));await expect(page.getByRole("button",{name:"Select DEMO-INV-B01"})).toBeEnabled();
});
