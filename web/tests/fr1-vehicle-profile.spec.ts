import {test,expect} from "@playwright/test";
import {url} from "../lib/screens";
import {architecture,kitTags} from "../lib/vehicle-profile";
test("FR-1-AC03-P/N: demo registration lookup populates profile and rejects unknown registration",async({page})=>{
 await page.goto(url("C04"));
 await page.getByLabel("Demo registration").fill("DEMO-028");
 await page.getByRole("button",{name:"Simulate lookup",exact:true}).click();
 await expect(page.getByLabel("Make",{exact:true})).toHaveValue("Tata");
 await expect(page.getByLabel("Model",{exact:true})).toHaveValue("Nexon EV");
 await expect(page.getByLabel("Model year")).toHaveValue("2024");
 await expect(page.getByLabel("Variant")).toHaveValue("Long range");
 await expect(page.getByRole("combobox",{name:"Powertrain",exact:true})).toHaveValue("Electric");
 await expect(page.getByText("High-voltage BMS and thermal loop kit",{exact:true})).toBeVisible();
 await page.getByLabel("Demo registration").fill("DEMO-999");
 await page.getByRole("button",{name:"Simulate lookup",exact:true}).click();
 await expect(page.getByText(/No matching sample registration/)).toBeVisible();
 await expect(page.getByLabel("Make",{exact:true})).toHaveValue("Tata");
 await page.getByLabel("Demo registration").fill("DEMO-028");
 await page.getByRole("button",{name:"Simulate lookup",exact:true}).click();
 await expect(page.getByText(/Sample profile found/)).toBeVisible();
 await page.getByRole("button",{name:"Save vehicle profile"}).click();
 await expect(page.getByRole("heading",{level:1,name:"Tata Nexon EV"})).toBeVisible();
});
test("FR-1-AC04-P/N: manual draft survives timeout and reload; new profile reaches booking and garage",async({page})=>{
 await page.goto("/app/");
 await page.getByRole("link",{name:/Diagnose a car problem/}).click();
 await page.getByRole("button",{name:"Look up or add a vehicle"}).click();
 await expect(page.getByRole("button",{name:"Save vehicle profile"})).toBeDisabled();
 await page.getByLabel("Make",{exact:true}).fill("Demo");
 await page.getByLabel("Model",{exact:true}).fill("Classic");
 await page.getByLabel("Model year").fill("2005");
 await page.getByLabel("Variant").fill("Base");
 await page.getByRole("combobox",{name:"Powertrain",exact:true}).selectOption("Petrol");
 await page.getByLabel("Demo registration").fill("DEMO-999");
 await page.getByRole("button",{name:"Simulate lookup timeout"}).click();
 await expect(page.getByText(/Lookup timed out/)).toBeVisible();
 await page.reload();
 await expect(page.getByLabel("Model",{exact:true})).toHaveValue("Classic");
 await expect(page.getByLabel("Model year")).toHaveValue("2005");
 await expect(page.locator('[data-view="X02"]').getByText("Mechanical / analog compression and vacuum kit",{exact:true})).toBeVisible();
 await page.getByRole("button",{name:"AC not cooling"}).click();
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await expect(page.getByText("Save the new vehicle profile or choose an existing vehicle.")).toBeVisible();
 await page.getByRole("button",{name:"Save vehicle profile"}).click();
 await expect(page.getByLabel("Your vehicle").locator("option:checked")).toHaveText("Demo Classic · 2005");
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await page.getByRole("button",{name:"Continue to customer"}).click();
 await expect(page.getByText("Demo Classic",{exact:true})).toBeVisible();
 await page.getByRole("button",{name:"Use sample location"}).click();
 await page.getByRole("button",{name:"Choose slot"}).click();
 await page.getByRole("button",{name:/12:30 PM/}).click();
 await page.getByRole("button",{name:"Review booking"}).click();
 await page.getByRole("checkbox").check();
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await page.getByRole("button",{name:"Simulate fee payment"}).click();
 await expect(page.getByRole("heading",{name:"Booking received"})).toBeVisible();
 await page.goto(url("C03"));
 await page.locator(".card").filter({has:page.getByRole("heading",{name:"Demo Classic",exact:true})}).getByRole("link",{name:"View profile"}).click();
 await expect(page.getByRole("heading",{level:1,name:"Demo Classic"})).toBeVisible();
 await page.reload();
 await expect(page.getByRole("heading",{level:1,name:"Demo Classic"})).toBeVisible();
});
test("X02 kit routing rules include mechanical, modern ICE/CNG and hybrid/BEV",()=>{
 expect(architecture(2005,"Petrol")).toBe("Mechanical");
 expect(architecture(2022,"Petrol")).toBe("ICE");
 expect(architecture(2024,"CNG")).toBe("CNG");
 expect(architecture(2024,"Hybrid")).toBe("Hybrid");
 expect(architecture(2024,"Electric")).toBe("BEV");
 expect(kitTags("Hybrid")).toEqual(["OBD","BMS"]);
 expect(kitTags("Mechanical")).toEqual(["ANALOG"]);
});
test("X02 visual captures on mobile and desktop in both themes",async({page})=>{
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});await page.goto(url("C04"));
  await expect(page.getByRole("button",{name:"Simulate lookup",exact:true})).toBeEnabled();
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/X02-"+width+"-"+theme+".png",fullPage:true});
  }
 }
});