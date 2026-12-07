import {test,expect,Page} from "@playwright/test";
import {implemented,pathsFor,url} from "../lib/screens";
async function signIn(page:Page,role="Administrator"){await page.goto(url("D01"));await page.getByLabel("Demo staff role").selectOption(role);await page.getByRole("checkbox").check();await page.getByRole("button",{name:"Enter operations workspace"}).click();await expect(page.getByRole("heading",{name:"Operations overview"})).toBeVisible();}
test("all 27 operations templates in both themes and viewports",async({page})=>{
 test.setTimeout(180000);await signIn(page);const external:string[]=[];page.on("request",r=>{if(!r.url().startsWith("http://127.0.0.1:4173")&&!r.url().startsWith("data:"))external.push(r.url())});
 for(const [width,height,device] of [[1440,900,"desktop"],[390,844,"mobile"]] as const){await page.setViewportSize({width,height});for(const theme of ["light","dark"]){for(const s of implemented.filter(x=>x.id.startsWith("D"))){await page.goto(pathsFor(s)[0]);await page.getByLabel("Appearance").selectOption(theme);await expect(page.locator("html")).toHaveAttribute("data-theme",theme);await expect(page.locator("main h1")).toBeVisible();expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();await page.screenshot({path:"test-results/ops/"+s.id+"-"+theme+"-"+device+".png",fullPage:true});}}}expect(external).toEqual([]);
});
test("role restrictions and qualified dispatch",async({page})=>{
 await signIn(page,"Dispatcher");await page.goto(url("D21"));await expect(page.getByRole("heading",{name:"Operations access required"})).toBeVisible();
 await page.goto(url("D06",{bookingId:"MT-2403"}));await expect(page.getByRole("button",{name:"Select Advocate 02"})).toBeDisabled();await page.getByRole("button",{name:"Select Advocate 01"}).click();await page.getByLabel("Assignment / reassignment reason").fill("Synthetic confirmation");await page.getByRole("button",{name:"Confirm mock assignment"}).click();await expect(page.getByText("Synthetic assignment updated; no notification sent.")).toBeVisible();
 await page.goto(url("D10"));await page.getByRole("button",{name:"Select Advocate 01"}).click();await page.getByLabel("Credential change reason").fill("Sample expiry");await page.getByRole("button",{name:"Simulate expiry"}).click();await page.goto(url("D06",{bookingId:"MT-2403"}));await expect(page.getByRole("button",{name:"Select Advocate 01"})).toBeDisabled();
});
test("independent reviewer receives advocate draft",async({page})=>{
 await page.goto(url("A01"));await page.getByRole("checkbox").check();await page.getByRole("button",{name:"Enter advocate workspace"}).click();
 await page.goto(url("A13"));await page.getByLabel("Severity").selectOption("UNKNOWN");await page.getByLabel("Plain-language explanation").fill("Sample unavailable measurement");await page.getByRole("button",{name:"Save finding for review"}).click();
 await page.goto(url("A07"));for(const name of ["Visual and identity","Accessible ECU modules","Engine / fuel","Brakes and steering","HVAC / thermal"])await page.getByLabel(name,{exact:true}).selectOption("OBSERVED");
 await page.goto(url("A22"));await page.getByRole("button",{name:"Submit sample report"}).click();
 await signIn(page,"Reviewer");await page.goto(url("D13"));await page.getByRole("link",{name:/MT-2401/}).click();
 await page.getByLabel("Independent review rationale").fill("Reviewed synthetic limitation");await page.getByRole("button",{name:"Approve sample report"}).click();await expect(page.getByText("Sample report approved for future publication; not published.")).toBeVisible();
 await page.goto(url("D13"));await expect(page.getByText("No pending sample reports")).toBeVisible();
});
