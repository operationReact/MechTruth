import {test,expect,Page} from "@playwright/test";
import {url} from "../lib/screens";
import {createGateway,gatewayState,diagnosticAllowed} from "../lib/diagnostic-access";
import {discoverModules} from "../lib/ecu-discovery";
const panel=(page:Page)=>page.locator('[data-view="X09"]');
async function signIn(page:Page){await page.goto(url("A01"));await page.getByRole("button",{name:"Enter advocate workspace"}).click();await page.goto(url("A08"));await expect(panel(page)).toBeVisible()}
test("FR-2-AC07-P/N: pending, denied, granted and expired protected access",async({page})=>{
 await signIn(page);const p=panel(page);
 await expect(p.getByRole("button",{name:"Request sample authorization"})).toBeDisabled();
 await page.getByRole("button",{name:"Simulate connect"}).click();
 await p.getByRole("button",{name:"Request sample authorization"}).click();
 await expect(p.getByText("PENDING",{exact:true})).toBeVisible();
 await p.getByRole("button",{name:"Simulate denial"}).click();
 await expect(p.getByText("DENIED",{exact:true})).toBeVisible();
 await p.getByRole("button",{name:"Request sample authorization"}).click();
 await p.getByRole("button",{name:"Simulate grant"}).click();
 await expect(p.getByText("GRANTED",{exact:true})).toBeVisible();
 await page.reload();await expect(p.getByText("GRANTED",{exact:true})).toBeVisible();
 await page.getByRole("link",{name:"Open telemetry"}).click();
 await page.getByRole("button",{name:"Discover sample ECU modules"}).click();
 const ecu=page.locator('[data-view="X07"]');
 await ecu.getByRole("combobox",{name:"Discovered module"}).selectOption("srs");
 await expect(ecu.getByText("Sample read available",{exact:true})).toBeVisible();
 await page.goto(url("A08"));await p.getByRole("button",{name:"Simulate gateway expiry"}).click();
 await expect(p.getByText("EXPIRED",{exact:true})).toBeVisible();
 await page.getByRole("link",{name:"Open telemetry"}).click();
 await page.getByRole("button",{name:"Discover sample ECU modules"}).click();
 await ecu.getByRole("combobox",{name:"Discovered module"}).selectOption("srs");
 await expect(ecu.getByText("Unavailable / unsupported",{exact:true})).toBeVisible();
 await expect(page.getByRole("button",{name:"Execute active test (disabled)"})).toBeDisabled();
});
test("X09: expired advocate credential blocks reads and unsupported equipment blocks authorization",async({page})=>{
 await signIn(page);await page.getByRole("button",{name:"Simulate connect"}).click();
 await page.getByRole("link",{name:"Open telemetry"}).click();await page.getByRole("button",{name:"Discover sample ECU modules"}).click();
 await page.goto(url("D01"));await page.getByRole("button",{name:"Enter operations workspace"}).click();
 await page.goto(url("D10"));await page.getByRole("button",{name:"Select Advocate 01"}).click();
 await page.getByLabel("Credential change reason").fill("Sample expiry");await page.getByRole("button",{name:"Simulate expiry"}).click();
 await page.goto(url("A01"));await page.getByRole("button",{name:"Enter advocate workspace"}).click();
 await page.goto(url("A09"));await expect(page.getByRole("button",{name:"Discover sample ECU modules"})).toBeDisabled();
 await expect(page.getByRole("button",{name:"Save sample trend snapshot"})).toBeDisabled();
 await page.goto(url("A08"));await expect(panel(page).getByRole("button",{name:"Request sample authorization"})).toBeDisabled();
 await page.getByRole("button",{name:"Simulate unsupported"}).click();
 await expect(panel(page).getByRole("button",{name:"Request sample authorization"})).toBeDisabled();
});
test("X09 policy fixture expires automatically and never grants BMS or active commands",()=>{
 const now=Date.parse("2026-12-09T00:00:00Z"),raw=JSON.stringify(createGateway("GRANTED",now));
 expect(gatewayState(raw,now)).toBe("GRANTED");expect(gatewayState(raw,now+900000)).toBe("EXPIRED");
 expect(gatewayState("invalid",now)).toBe("NOT_REQUESTED");
 expect(diagnosticAllowed({"MT:device":"SIMULATED_CONNECTED","advisor-01:credential":"EXPIRED"},"MT:","ICE")).toBe(false);
 expect(discoverModules("BEV",true).find(m=>m.id==="bms")?.state).toBe("UNAVAILABLE");
});
test("X09 responsive evidence",async({page})=>{
 await signIn(page);await page.getByRole("button",{name:"Simulate connect"}).click();
 await panel(page).getByRole("button",{name:"Request sample authorization"}).click();
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/X09-"+width+"-"+theme+".png",fullPage:true});
  }
 }
});