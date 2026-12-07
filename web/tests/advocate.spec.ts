import {test,expect} from "@playwright/test";
import {implemented,pathsFor,url} from "../lib/screens";
async function signIn(page:import("@playwright/test").Page){
 await page.goto(url("A01"));await page.getByRole("checkbox").check();await page.getByRole("button",{name:"Enter advocate workspace"}).click();await expect(page.getByRole("heading",{name:"Today’s workspace"})).toBeVisible();
}
test("advocate access and all 25 templates in two themes",async({page})=>{
 test.setTimeout(120000);
 await page.goto(url("A04"));await expect(page.getByRole("heading",{name:"Advocate sign-in required"})).toBeVisible();await signIn(page);
 const external:string[]=[];page.on("request",r=>{if(!r.url().startsWith("http://127.0.0.1:4173")&&!r.url().startsWith("data:"))external.push(r.url())});
 for(const [w,h,device] of [[1440,900,"desktop"],[390,844,"mobile"]] as const){
 await page.setViewportSize({width:w,height:h});
 for(const theme of ["light","dark"]){for(const s of implemented.filter(x=>x.id.startsWith("A"))){
 await page.goto(pathsFor(s)[0]);await page.getByLabel("Appearance").selectOption(theme);await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
 await expect(page.locator("main h1")).toBeVisible();await expect(page.getByText("Demo data",{exact:true})).toBeVisible();
 expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
 await page.screenshot({path:"test-results/advocate/"+s.id+"-"+theme+"-"+device+".png",fullPage:true});
 }}}
 expect(external).toEqual([]);
});
test("assigned case, evidence proof gate and review draft",async({page})=>{
 await signIn(page);
 await page.goto(url("A04",{bookingId:"MT-DEMO"}));await expect(page.getByRole("heading",{name:"Case access unavailable"})).toBeVisible();
 await page.goto(url("A13"));await page.getByLabel("Severity").selectOption("MONITOR");
 await page.getByLabel("Plain-language explanation").fill("Synthetic observation only.");
 await expect(page.getByRole("button",{name:"Save finding for review"})).toBeDisabled();
 await page.goto(url("A11"));await page.getByRole("button",{name:"Queue bundled sample"}).click();
 await page.goto(url("A12"));await page.getByRole("button",{name:"Simulate verification"}).click();
 await page.goto(url("A13"));await expect(page.getByRole("button",{name:"Save finding for review"})).toBeEnabled();await page.getByRole("button",{name:"Save finding for review"}).click();
 await page.goto(url("A07"));
 for(const name of ["Visual and identity","Accessible ECU modules","Engine / fuel","Brakes and steering","HVAC / thermal"])await page.getByLabel(name,{exact:true}).selectOption("OBSERVED");
 await page.goto(url("A22"));await expect(page.getByRole("button",{name:"Submit sample report"})).toBeEnabled();await page.getByRole("button",{name:"Submit sample report"}).click();await expect(page.getByText("REVIEW_PENDING",{exact:true})).toBeVisible();
 await page.goto(url("A17"));await expect(page.getByRole("button",{name:"Negotiation workspace"})).toBeDisabled();
});
