import {test,expect,Page} from "@playwright/test";
import {url} from "../lib/screens";
const png=Buffer.from("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a3l0AAAAASUVORK5CYII=","base64");
const pdf=Buffer.from("%PDF-1.4\n% synthetic fixture for file selection\n%%EOF");
async function openAudit(page:Page){
 await page.goto("/app/");
 await page.getByRole("link",{name:/Audit a workshop quote/}).click();
 await expect(page.getByLabel("Choose quote document")).toBeEnabled();
}
test("X03 / FR-1-AC05-N: reject empty, oversized, invalid signatures; retry and clear",async({page})=>{
 await openAudit(page);
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await expect(page.getByText("Select a valid workshop estimate before continuing.")).toBeVisible();
 const file=page.getByLabel("Choose quote document");
 await file.setInputFiles({name:"empty.pdf",mimeType:"application/pdf",buffer:Buffer.alloc(0)});
 await expect(page.getByRole("alert")).toHaveText("The document is empty.");
 await file.setInputFiles({name:"oversized.pdf",mimeType:"application/pdf",buffer:Buffer.alloc(5*1024*1024+1)});
 await expect(page.getByRole("alert")).toHaveText("The document exceeds the 5 MB demo limit.");
 await file.setInputFiles({name:"invalid.pdf",mimeType:"application/pdf",buffer:Buffer.from("not a PDF")});
 await expect(page.getByRole("alert")).toHaveText("Select a valid PDF, PNG or JPEG document.");
 await page.getByRole("button",{name:"Retry selected file"}).click();
 await expect(page.getByRole("alert")).toHaveText("Select a valid PDF, PNG or JPEG document.");
 await file.setInputFiles({name:"sample.png",mimeType:"image/png",buffer:png});
 await expect(page.getByAltText("Selected workshop quote preview")).toBeVisible();
 await page.getByRole("button",{name:"Remove document"}).click();
 await expect(page.getByAltText("Selected workshop quote preview")).toHaveCount(0);
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await expect(page.getByText("Select a valid workshop estimate before continuing.")).toBeVisible();
});
test("X03 / FR-1-AC05-P: document survives reload, authentication and payment; distinct booking retains metadata",async({page})=>{
 await openAudit(page);
 await page.getByLabel("Choose quote document").setInputFiles({name:"demo-workshop.png",mimeType:"image/png",buffer:png});
 await expect(page.getByAltText("Selected workshop quote preview")).toBeVisible();
 await page.reload();
 await expect(page.getByAltText("Selected workshop quote preview")).toBeVisible();
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await page.getByRole("button",{name:"Continue to customer"}).click();
 await expect(page.getByAltText("Selected workshop quote preview")).toBeVisible();
 await page.getByRole("checkbox").check();
 await page.getByRole("button",{name:"Continue",exact:true}).click();
 await expect(page.getByRole("button",{name:"Simulate fee payment"})).toBeEnabled();
 await page.getByRole("button",{name:"Simulate fee payment"}).click();
 await expect(page.getByRole("heading",{name:"Booking received"})).toBeVisible();
 await page.getByRole("link",{name:"Track service"}).click();
 await expect(page.getByAltText("Selected workshop quote preview")).toBeVisible();
 const booked=await page.evaluate(()=>{const s=JSON.parse(localStorage.getItem("mt-demo-v1")!);return s.bookings.find((b:{id:string})=>b.id===s.draft.bookingId)});
 expect(booked.quoteDocument.name).toBe("demo-workshop.png");
 expect(booked.quoteDocument.source).toBe("LOCAL");
 await page.getByRole("button",{name:"Simulate advisor assignment"}).click();
 await page.goto("/advocate/login/");
 await page.getByRole("button",{name:/Continue|Sign in|Enter/i}).first().click();
 await page.goto(url("A14",{bookingId:booked.id}));
 await expect(page.getByAltText("Selected workshop quote preview")).toBeVisible();
 await expect(page.getByText(/No OCR has been performed/)).toBeVisible();
});
test("X03: PDF local viewer link and responsive visual evidence",async({page})=>{
 await openAudit(page);
 await page.getByLabel("Choose quote document").setInputFiles({name:"fixture.pdf",mimeType:"application/pdf",buffer:pdf});
 await expect(page.getByRole("link",{name:"Open PDF preview"})).toHaveAttribute("href",/^blob:/);
 for(const [width,height] of [[390,844],[1440,900]]){
  await page.setViewportSize({width,height});
  for(const theme of ["light","dark"]){
   await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);
   await expect(page.locator("html")).toHaveAttribute("data-theme",theme);
   expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
   await page.screenshot({path:"test-results/frames/X03-"+width+"-"+theme+".png",fullPage:true});
  }
 }
});