import {test,expect,Page} from "@playwright/test";
import {url} from "../lib/screens";
async function stored(page:Page){return page.evaluate(()=>JSON.parse(localStorage.getItem("mt-demo-v1")!))}
async function faultToPayment(page:Page,symptom="AC not cooling"){
 await page.goto("/app/");
 await page.getByRole("link",{name:/Diagnose a car problem/}).click();
 await page.getByRole("button",{name:symptom,exact:true}).click();
 await page.getByRole("button",{name:"Continue"}).click();
 const login=page.getByRole("button",{name:"Continue to customer"}),location=page.getByRole("button",{name:"Use sample location"});
 await expect(login.or(location).first()).toBeVisible();
 if(await login.isVisible())await login.click();
 await page.getByRole("button",{name:"Use sample location"}).click();
 await page.getByRole("button",{name:"Choose slot"}).click();
 await page.getByRole("button",{name:/12:30 PM/}).click();
 await page.getByRole("button",{name:"Review booking"}).click();
 await page.getByRole("checkbox").check();
 await page.getByRole("button",{name:"Continue"}).click();
 await expect(page.getByRole("heading",{name:"Confirm service fee"})).toBeVisible();
 await expect(page.getByRole("button",{name:"Simulate fee payment"})).toBeEnabled();
 await expect.poll(async()=>{const s=await stored(page);return !!s.draft.bookingId&&s.draft.consent&&s.draft.issue===symptom}).toBe(true);
}
test("FR-1-AC06-N: failure, pending, cancellation and retries never duplicate bookings",async({page})=>{
 await page.goto(url("C13"));
 await expect(page.getByRole("button",{name:"Simulate fee payment"})).toBeDisabled();
 await faultToPayment(page);
 const before=(await stored(page)).bookings.length;
 const intent=(await stored(page)).draft.bookingId;
 for(const outcome of ["pending","failure","cancelled"]){
  await page.getByLabel("Simulated outcome").selectOption(outcome);
  await page.getByRole("button",{name:"Simulate fee payment"}).click();
  await expect(page.getByText("Simulated "+outcome+". You may retry.")).toBeVisible();
  await expect.poll(async()=>{const s=await stored(page);return [s.bookings.length,s.draft.bookingId,s.draft.payment]}).toEqual([before,intent,outcome]);
  await page.reload();
  await expect(page.getByText("Simulated "+outcome+". You may retry.")).toBeVisible();
 }
 await page.getByLabel("Simulated outcome").selectOption("success");
 await page.getByRole("button",{name:"Simulate fee payment"}).click();
 await expect(page.getByRole("heading",{name:intent})).toBeVisible();
 await expect.poll(async()=>(await stored(page)).bookings.length).toBe(before+1);
 await page.goto(url("C13"));
 await expect(page.getByRole("link",{name:"View existing booking"})).toBeVisible();
 await expect(page.getByRole("button",{name:"Simulate fee payment"})).toHaveCount(0);
 await page.getByRole("link",{name:"View existing booking"}).click();
 await expect(page.getByRole("heading",{name:intent})).toBeVisible();
 await expect.poll(async()=>(await stored(page)).bookings.length).toBe(before+1);
});
test("FR-1-AC06-P: two distinct bookings survive reload and navigate across actors",async({page})=>{
 await faultToPayment(page);
 const first=(await stored(page)).draft.bookingId;
 await page.getByRole("button",{name:"Simulate fee payment"}).click();
 await expect(page.getByRole("heading",{name:first})).toBeVisible();
 await faultToPayment(page,"Unusual noise");
 const second=(await stored(page)).draft.bookingId;
 expect(second).not.toEqual(first);
 await page.getByRole("button",{name:"Simulate fee payment"}).click();
 await expect(page.getByRole("heading",{name:second})).toBeVisible();
 await page.reload();
 await expect(page.getByRole("heading",{name:second})).toBeVisible();
 for(const [id,symptom] of [[first,"AC not cooling"],[second,"Unusual noise"]]){
  await page.goto(url("C15"));
  await expect(page.getByText(new RegExp(id)).first()).toBeVisible();
  const record=(await stored(page)).bookings.find((b:{id:string})=>b.id===id);
  expect(record.issue).toBe(symptom);
  await page.goto(url("C16",{bookingId:id}));
  await expect(page.getByText(new RegExp(id)).first()).toBeVisible();
 }
 await page.goto("/ops/login/");
 await page.getByRole("button",{name:"Enter operations workspace"}).click();
 for(const id of [first,second]){
  await page.goto(url("D03"));
  await page.getByRole("link",{name:id,exact:true}).click();
  await expect(page.getByText(new RegExp(id)).first()).toBeVisible();
 }
 expect((await stored(page)).bookings.filter((b:{id:string})=>[first,second].includes(b.id))).toHaveLength(2);
});