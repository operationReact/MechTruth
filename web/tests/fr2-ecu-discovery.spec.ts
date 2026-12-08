import {test,expect,Page} from "@playwright/test";
import {url} from "../lib/screens";
import {discoverModules,canDiscover,buildScan,savedFault} from "../lib/ecu-discovery";
async function signIn(page:Page){await page.goto(url("A01"));await page.getByRole("button",{name:"Enter advocate workspace"}).click();await page.goto(url("A09"));await expect(page.getByRole("heading",{name:"ECU module discovery"})).toBeVisible()}
const panel=(page:Page)=>page.locator('[data-view="X07"]');
async function connect(page:Page){await page.goto(url("A08"));await page.getByRole("button",{name:"Simulate connect"}).click();await page.getByRole("link",{name:"Open telemetry"}).click()}
test("X07 / FR-2-AC03: distinguish readable, unavailable and untested modules; block disconnected discovery",async({page})=>{
 await signIn(page);const p=panel(page);
 await expect(p.getByRole("button",{name:"Discover sample ECU modules"})).toBeDisabled();
 await connect(page);await p.getByRole("button",{name:"Discover sample ECU modules"}).click();
 await expect(p.getByRole("combobox",{name:"Discovered module"})).toHaveValue("ecm");
 await expect(p.getByRole("combobox",{name:"Fault code"})).toHaveValue("P0300");
 await p.getByRole("combobox",{name:"Discovered module"}).selectOption("srs");
 await expect(p.getByText("Unavailable / unsupported",{exact:true})).toBeVisible();
 await expect(p.getByRole("combobox",{name:"Fault code"})).toHaveCount(0);
 await p.getByRole("combobox",{name:"Discovered module"}).selectOption("eps");
 await expect(p.getByText("Not tested",{exact:true})).toBeVisible();
 await p.getByRole("combobox",{name:"Discovered module"}).selectOption("abs");
 await expect(p.getByText(/No fault codes in this sample response/)).toBeVisible();
 await page.goto(url("A08"));await page.getByRole("button",{name:"Simulate unsupported"}).click();
 await page.getByRole("link",{name:"Open telemetry"}).click();
 await expect(p.getByRole("button",{name:"Discover sample ECU modules"})).toBeDisabled();
 await expect(p.getByRole("button",{name:"Save sample fault record"})).toBeDisabled();
});
test("X07 / FR-2-AC04/06: freeze-frame units, provenance and timestamp persist; duplicate blocked and architecture archives scan",async({page})=>{
 await signIn(page);await connect(page);const p=panel(page);
 await p.getByRole("button",{name:"Discover sample ECU modules"}).click();
 await expect(p.getByText("850 rpm",{exact:true})).toBeVisible();
 await expect(p.getByText("82 °C",{exact:true})).toBeVisible();
 await p.getByRole("button",{name:"Save sample fault record"}).click();
 await expect(p.getByRole("button",{name:"Sample record saved"})).toBeDisabled();
 await page.reload();
 await expect(p.getByRole("button",{name:"Sample record saved"})).toBeDisabled();
 const history=await page.evaluate(()=>JSON.parse(JSON.parse(localStorage.getItem("mt-demo-v1")!).flags["MT-2401:ecu:history"]));
 expect(history).toHaveLength(1);expect(history[0].source).toBe("SYNTHETIC_FIXTURE");expect(Number.isNaN(Date.parse(history[0].capturedAt))).toBe(false);
 await p.getByRole("combobox",{name:"Discovered module"}).selectOption("bcm");
 await expect(p.getByText("No freeze-frame data in this sample response.")).toBeVisible();
 await page.goto(url("A07"));await page.getByRole("combobox",{name:"Architecture",exact:true}).selectOption("BEV");
 await page.goto(url("A09"));
 await expect(p.getByRole("combobox",{name:"Discovered module"})).toHaveCount(0);
 await expect(p.getByText("No sample fault records saved.")).toBeVisible();
 await expect(p.getByRole("button",{name:"Discover sample ECU modules"})).toBeDisabled();
 await connect(page);await p.getByRole("button",{name:"Discover sample ECU modules"}).click();
 await expect(p.getByRole("combobox",{name:"Discovered module"}).locator('option[value="ecm"]')).toHaveCount(0);
 await p.getByRole("combobox",{name:"Discovered module"}).selectOption("bms");
 await expect(p.getByText("Unavailable / unsupported",{exact:true})).toBeVisible();
});
test("X07 module fixtures never expose unsupported freeze frames or mechanical ECU scan",()=>{
 expect(discoverModules("Mechanical")).toEqual([]);
 expect(canDiscover("Mechanical","SIMULATED_CONNECTED",false)).toBe(false);
 expect(canDiscover("ICE","SIMULATED_CONNECTED",true)).toBe(false);
 expect(discoverModules("BEV").some(m=>m.id==="ecm")).toBe(false);
 const scan=buildScan("ICE","fixture","2026-12-09T00:00:00Z");
 expect(savedFault(scan,"srs","P0300","now")).toBeNull();
 expect(savedFault(scan,"ecm","P0300","now")?.fault.frame[0].unit).toBe("rpm");
});
test("X07 responsive scan preview captures",async({page})=>{
 await signIn(page);await connect(page);await panel(page).getByRole("button",{name:"Discover sample ECU modules"}).click();
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/X07-"+width+"-"+theme+".png",fullPage:true});
  }
 }
});