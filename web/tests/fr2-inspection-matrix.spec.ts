import {test,expect,Page} from "@playwright/test";
import {url} from "../lib/screens";
import {architectures,subsystems,inspectionItems,inspectionKey,architectureChange,inspectionComplete} from "../lib/inspection-matrix";
async function openMatrix(page:Page){
 await page.goto(url("A01"));await page.getByRole("button",{name:"Enter advocate workspace"}).click();
 await page.goto(url("A07",{bookingId:"MT-2401"}));
 await expect(page.getByRole("combobox",{name:"Architecture",exact:true})).toBeVisible();
}
const matrix=(page:Page)=>page.locator('[data-view="X06"]');
test("FR-2-AC01/02-P/N: all six architectures cover applicable subsystem groups with unique stable IDs",async({page})=>{
 await openMatrix(page);
 for(const era of architectures){
  const items=inspectionItems(era);
  expect(new Set(items.map(x=>x.id)).size).toBe(items.length);
  expect(new Set(items.map(x=>x.subsystem))).toEqual(new Set(subsystems));
  await matrix(page).getByRole("combobox",{name:"Architecture",exact:true}).selectOption(era);
  for(const group of subsystems)await expect(matrix(page).getByRole("heading",{name:group,exact:true})).toBeVisible();
  for(const item of items)await expect(matrix(page).getByRole("combobox",{name:item.label,exact:true})).toBeVisible();
  if(era==="Mechanical")await expect(matrix(page).getByRole("combobox",{name:"Authorized BMS read",exact:true})).toHaveCount(0);
  if(era==="BEV")await expect(matrix(page).getByRole("combobox",{name:"Engine / fuel",exact:true})).toHaveCount(0);
 }
 expect(inspectionItems("INVALID")).toEqual([]);
});
test("FR-2-AC03-P/N: unavailable, not tested and non-applicability require reasons",async({page})=>{
 await openMatrix(page);
 const p=matrix(page),name="Engine / fuel";
 const item=p.getByRole("combobox",{name,exact:true});
 for(const status of ["UNAVAILABLE","NOT_TESTED","NOT_APPLICABLE"]){
  await item.selectOption(status);
  await expect(p.getByText("0/"+inspectionItems("ICE").length+" recorded",{exact:true})).toBeVisible();
  await p.getByLabel("Reason — "+name,{exact:true}).fill("Synthetic limitation");
  await expect(p.getByText("1/"+inspectionItems("ICE").length+" recorded",{exact:true})).toBeVisible();
 }
 await page.reload();
 await expect(item).toHaveValue("NOT_APPLICABLE");
 await expect(p.getByLabel("Reason — "+name,{exact:true})).toHaveValue("Synthetic limitation");
 await page.goto(url("A22"));
 await expect(page.getByRole("button",{name:"Submit sample report"})).toBeDisabled();
});
test("FR-2-AC06-P/N: architecture change archives prior results, proof and report; switching back is fresh",async({page})=>{
 await openMatrix(page);
 await matrix(page).getByRole("combobox",{name:"Engine / fuel",exact:true}).selectOption("OBSERVED");
 await page.goto(url("A11"));await page.getByRole("button",{name:"Queue bundled sample"}).click();
 await page.goto(url("A12"));await page.getByRole("button",{name:"Simulate verification"}).click();
 await page.goto(url("A07"));
 await matrix(page).getByRole("combobox",{name:"Architecture",exact:true}).selectOption("BEV");
 await expect(matrix(page).getByRole("combobox",{name:"Authorized BMS read",exact:true})).toHaveValue("PENDING");
 await matrix(page).getByRole("combobox",{name:"Architecture",exact:true}).selectOption("ICE");
 await expect(matrix(page).getByRole("combobox",{name:"Engine / fuel",exact:true})).toHaveValue("PENDING");
 await page.reload();
 await expect(matrix(page).getByRole("combobox",{name:"Engine / fuel",exact:true})).toHaveValue("PENDING");
 const flags=await page.evaluate(()=>JSON.parse(localStorage.getItem("mt-demo-v1")!).flags);
 const history=JSON.parse(flags["MT-2401:architectureHistory"]);
 expect(history[0].archived[inspectionKey("ICE","engine","status")]).toBe("OBSERVED");
 expect(history[0].archived.evidence).toBe("SERVER_VERIFIED");
 expect(flags["MT-2401:evidence"]).toBeUndefined();
 await page.goto(url("A22"));await expect(page.getByRole("button",{name:"Submit sample report"})).toBeDisabled();
 const locked={"MT-2401:report":"REVIEW_PENDING","MT-2401:era":"ICE"};
 expect(architectureChange(locked,"MT-2401","ICE","BEV","test")).toEqual(locked);
 expect(inspectionComplete([],()=> "OBSERVED","ICE")).toBe(false);
});
test("X06 responsive matrix captures across architectures, light/dark and mobile/desktop",async({page})=>{
 await openMatrix(page);
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   for(const era of ["Mechanical","ICE","BEV"]){
    await matrix(page).getByRole("combobox",{name:"Architecture",exact:true}).selectOption(era);
    expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
    await page.screenshot({path:"test-results/frames/X06-"+era+"-"+width+"-"+theme+".png",fullPage:true});
   }
  }
 }
});