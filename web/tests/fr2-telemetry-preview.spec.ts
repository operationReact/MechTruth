import {test,expect,Page} from "@playwright/test";
import {url} from "../lib/screens";
import {buildScan} from "../lib/ecu-discovery";
import {availableTrends,activePreview,buildSnapshot,segments} from "../lib/telemetry-preview";
const panel=(page:Page)=>page.locator('[data-view="X08"]');
async function open(page:Page){
 await page.goto(url("A01"));await page.getByRole("button",{name:"Enter advocate workspace"}).click();
 await page.goto(url("A08"));await page.getByRole("button",{name:"Simulate connect"}).click();await page.getByRole("link",{name:"Open telemetry"}).click();
 await expect(panel(page).getByText("Discover sample ECU modules first.")).toBeVisible();
 await page.getByRole("button",{name:"Discover sample ECU modules"}).click();
}
test("X08: synthetic trends, target gaps, snapshot persistence and deduplication",async({page})=>{
 await open(page);const p=panel(page);
 await expect(p.getByRole("combobox",{name:"Telemetry parameter"})).toHaveValue("engine-speed");
 await expect(p.getByRole("img",{name:"Engine speed synthetic trend chart"})).toBeVisible();
 await p.getByText("View sample data table",{exact:true}).click();
 await expect(p.getByRole("cell",{name:"Unavailable",exact:true})).toBeVisible();
 await p.getByRole("button",{name:"Save sample trend snapshot"}).click();
 await expect(p.getByRole("button",{name:"Trend snapshot saved"})).toBeDisabled();
 await page.reload();await expect(p.getByRole("button",{name:"Trend snapshot saved"})).toBeDisabled();
 await p.getByRole("combobox",{name:"Telemetry parameter"}).selectOption("coolant");
 await p.getByRole("button",{name:"Save sample trend snapshot"}).click();
 await expect(p.getByRole("button",{name:"Trend snapshot saved"})).toBeDisabled();
 const history=await page.evaluate(()=>JSON.parse(JSON.parse(localStorage.getItem("mt-demo-v1")!).flags["MT-2401:telemetry:history"]));
 expect(history).toHaveLength(2);expect(history[0].source).toBe("SYNTHETIC_FIXTURE");expect(history[0].trend.points[3].actual).toBeNull();
 await page.goto(url("A07"));await page.getByRole("combobox",{name:"Architecture",exact:true}).selectOption("BEV");await page.goto(url("A09"));
 await expect(p.getByText("No saved trend snapshots.")).toBeVisible();
 await expect(p.getByText("Discover sample ECU modules first.")).toBeVisible();
});
test("X08: active-test preview gated by module and adapter; execution always disabled",async({page})=>{
 await open(page);const p=panel(page);
 await expect(p.getByRole("button",{name:"Execute active test (disabled)"})).toBeDisabled();
 await p.getByRole("button",{name:"View sample active-test requirements"}).click();
 await expect(p.getByText(/No command or test result has been generated/)).toBeVisible();
 await p.getByRole("combobox",{name:"Active-test module"}).selectOption("srs");
 await expect(p.getByRole("button",{name:"View sample active-test requirements"})).toBeDisabled();
 await page.goto(url("A08"));await page.getByRole("button",{name:"Disconnect",exact:true}).click();await page.getByRole("link",{name:"Open telemetry"}).click();
 await expect(p.getByRole("button",{name:"Save sample trend snapshot"})).toBeDisabled();
 await expect(p.getByRole("button",{name:"View sample active-test requirements"})).toBeDisabled();
});
test("X08 fixture contract: gap segmentation and module availability",()=>{
 const scan=buildScan("ICE","sample","2026-12-09T00:00:00Z");
 const speed=availableTrends(scan).find(t=>t.id==="engine-speed")!;
 expect(segments(speed.points,"actual").map(s=>s.length)).toEqual([3,1]);
 expect(availableTrends(buildScan("Mechanical","sample","now"))).toEqual([]);
 expect(availableTrends(buildScan("BEV","sample","now")).some(t=>t.moduleId==="ecm")).toBe(false);
 expect(buildSnapshot(scan,"unknown","id","now")).toBeNull();
 expect(activePreview(scan,"srs")).toBe("UNAVAILABLE");
});
test("X08 responsive telemetry evidence",async({page})=>{
 await open(page);
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/X08-"+width+"-"+theme+".png",fullPage:true});
  }
 }
});