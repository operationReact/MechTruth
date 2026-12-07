import {test,expect} from "@playwright/test";
import {implemented,inventory,pathsFor} from "../lib/screens";
test("planned inventory and implemented public/customer paths",async({page})=>{
 expect(inventory.length).toBe(96);expect(implemented.length).toBe(96);
 const external:string[]=[];page.on("request",r=>{if(!r.url().startsWith("http://127.0.0.1:4173")&&!r.url().startsWith("data:"))external.push(r.url())});
 for(const s of implemented.filter(x=>["C","W"].includes(x.id[0]))){await page.goto(pathsFor(s)[0]);await expect(page.locator("main h1")).toBeVisible();await expect(page.getByText("Demo data",{exact:true})).toBeVisible();}
 expect(external).toEqual([]);
});
test("theme persists across pages and reload, mobile no overflow",async({page})=>{
 await page.setViewportSize({width:390,height:844});await page.goto("/app/");
 await page.getByRole("banner").getByLabel("Appearance").selectOption("dark");await expect(page.locator("html")).toHaveAttribute("data-theme","dark");
 await page.getByRole("link",{name:"My Garage",exact:true}).click();await expect(page.locator("html")).toHaveAttribute("data-theme","dark");
 await page.reload();await expect(page.locator("html")).toHaveAttribute("data-theme","dark");
 expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
 await page.getByRole("banner").getByLabel("Appearance").selectOption("light");await expect(page.locator("html")).toHaveAttribute("data-theme","light");
});
test("synthetic fault booking and OTP resume",async({page})=>{
 await page.goto("/app/");await page.getByRole("link",{name:/Diagnose a car problem/}).click();
 await page.getByRole("button",{name:"AC not cooling"}).click();
 await page.getByRole("button",{name:"Continue"}).click();
 await page.getByLabel("Demo mobile identifier").fill("DEMO-OWNER");
 await page.getByRole("button",{name:"Simulate OTP"}).click();
 await page.getByLabel("Demo OTP").fill("123456");await page.getByRole("button",{name:"Verify demo code"}).click();
 await page.getByRole("button",{name:"Use sample location"}).click();
 await page.getByRole("button",{name:"Choose slot"}).click();
 await page.getByRole("button",{name:/12:30 PM/}).click();
 await page.getByRole("button",{name:"Review booking"}).click();
 await page.getByRole("checkbox").check();await page.getByRole("button",{name:"Continue"}).click();
 await page.getByRole("button",{name:"Simulate fee payment"}).click();await expect(page.getByRole("heading",{name:"Booking received"})).toBeVisible();
 await page.getByRole("link",{name:"Track service"}).click();await page.getByRole("button",{name:"Simulate advisor assignment"}).click();await expect(page.getByText("Advocate 01",{exact:true})).toBeVisible();
});
test("capture all customer and public screens in both themes",async({page})=>{
 test.setTimeout(240000);
 for(const [width,height,label] of [[1440,900,"desktop"],[390,844,"mobile"]] as const){
  await page.setViewportSize({width,height});
  for(const theme of ["light","dark"]){for(const id of implemented.filter(x=>["C","W"].includes(x.id[0])).map(x=>x.id)){
   const screen=implemented.find(x=>x.id===id)!;await page.goto(pathsFor(screen)[0]);await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/"+id+"-"+theme+"-"+label+".png",fullPage:true});
  }}
 }
});
