import {test,expect} from "@playwright/test";
test("all actor login screens accept blank or arbitrary demo input and route directly",async({page})=>{
 await page.setViewportSize({width:390,height:844});await page.goto("/welcome/");
 const external:string[]=[];page.on("request",r=>{if(!r.url().startsWith("http://127.0.0.1:4173")&&!r.url().startsWith("data:"))external.push(r.url())});
 for(const theme of ["light","dark"]){await page.goto("/welcome/");await page.getByRole("banner").getByLabel("Appearance").selectOption(theme);await page.screenshot({path:"test-results/entry/welcome-"+theme+".png",fullPage:true});
 for(const [actor,button,destination] of [["Customer login","Continue to customer","/app/"],["Advocate login","Enter advocate workspace","/advocate/"],["Corporate login","Enter fleet workspace","/fleet/"],["Staff login","Enter operations workspace","/ops/"]]){
 await page.getByRole("link",{name:new RegExp(actor)}).click();await expect(page.locator("main h2")).toHaveText("Welcome back");await expect(page.locator("html")).toHaveAttribute("data-theme",theme);expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBeTruthy();
 await page.screenshot({path:"test-results/entry/"+actor.split(" ")[0]+"-"+theme+".png",fullPage:true});
 if(theme==="dark")await page.locator("main form input").first().fill("anything");
 await page.getByRole("button",{name:button}).click();await expect(page).toHaveURL(destination);await page.getByRole("link",{name:"Switch user"}).click();await expect(page).toHaveURL("/welcome/");}}
 await page.getByRole("link",{name:/Customer login/}).click();await page.getByRole("button",{name:"Preview OTP screen (optional)"}).click();await page.getByLabel("Demo OTP").fill("arbitrary");await page.getByRole("button",{name:"Verify and continue"}).click();await expect(page).toHaveURL("/app/");expect(external).toEqual([]);
});
