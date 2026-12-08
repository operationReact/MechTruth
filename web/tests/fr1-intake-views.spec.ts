import {test,expect} from "@playwright/test";
import {url} from "../lib/screens";
test("FR-1-AC02-P/N: track modes and urgency are isolated, with no invalid remote PPI or diagnostic mode",async({page})=>{
 await page.goto("/app/");
 await page.getByRole("link",{name:/Diagnose a car problem/}).click();
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true})).toHaveValue("DOORSTEP");
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true}).locator("option")).toHaveCount(2);
 await page.getByRole("combobox",{name:"Service mode",exact:true}).selectOption("WORKSHOP");
 await page.getByRole("combobox",{name:"Urgency",exact:true}).selectOption("EXPRESS");
 await page.getByRole("button",{name:"AC not cooling"}).click();
 await page.reload();
 await expect(page.getByRole("combobox",{name:"Urgency",exact:true})).toHaveValue("EXPRESS");
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true})).toHaveValue("WORKSHOP");
 await page.goto(url("C07"));
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true})).toHaveValue("REMOTE");
 await expect(page.getByRole("combobox",{name:"Urgency",exact:true})).toHaveValue("STANDARD");
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true}).locator("option")).toHaveCount(2);
 await page.goto(url("C08"));
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true})).toHaveValue("SELLER");
 await expect(page.getByRole("combobox",{name:"Service mode",exact:true}).locator("option")).toHaveCount(1);
});
test("X04: seller details and permission are required separately from booking consent",async({page})=>{
 await page.goto("/app/");
 await page.getByRole("link",{name:/Inspect a used car/}).click();
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await expect(page.getByText("Enter the seller name and location and confirm seller permission.")).toBeVisible();
 await page.getByLabel("Seller / dealer name").fill("Demo seller");
 await page.getByLabel("Seller inspection location").fill("Demo used-car yard");
 await page.getByLabel("Confirm seller permission for the inspection (demo)").check();
 await page.getByLabel("Seller inspection location").fill("Demo dealer B");
 await expect(page.getByLabel("Confirm seller permission for the inspection (demo)")).not.toBeChecked();
 await page.getByLabel("Confirm seller permission for the inspection (demo)").check();
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await page.getByRole("button",{name:"Continue to customer"}).click();
 await expect(page.getByLabel("Sample location")).toHaveValue("Demo dealer B");
 await page.getByRole("button",{name:"Choose slot"}).click();
 await page.getByRole("button",{name:/08:30 AM/}).click();
 await page.getByRole("button",{name:"Review booking"}).click();
 await expect(page.getByRole("checkbox")).not.toBeChecked();
 await expect(page.getByRole("button",{name:"Continue",exact:true})).toBeDisabled();
 await page.getByRole("checkbox").check();
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await expect(page.getByRole("button",{name:"Simulate fee payment"})).toBeEnabled();
 await page.getByRole("button",{name:"Simulate fee payment"}).click();
 await expect(page.getByRole("heading",{name:"Booking received"})).toBeVisible();
});
test("X01/X04: capture subview states in both themes and device sizes",async({page})=>{
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});await page.goto(url("C08"));
  await expect(page.getByRole("combobox",{name:"Service mode",exact:true})).toHaveValue("SELLER");
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/X01-X04-"+width+"-"+theme+".png",fullPage:true});
  }
 }
});