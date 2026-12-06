from playwright.sync_api import sync_playwright, expect
from urllib.request import urlopen
from urllib.error import HTTPError
import time
BASE="http://127.0.0.1:8080"
for _ in range(40):
    try:
        with urlopen(BASE+"/health",timeout=2) as r:
            if r.status==200: break
    except OSError: time.sleep(1)
else: raise RuntimeError("Service not ready")
try:
    urlopen(BASE+"/control-center/index.html",timeout=5)
    raise AssertionError("Dashboard accessible without auth")
except HTTPError as e:
    assert e.code==401, e.code
with sync_playwright() as p:
    browser=p.chromium.launch()
    context=browser.new_context(http_credentials={"username":"ci-reader","password":"ci-api-password"},viewport={"width":1280,"height":900})
    page=context.new_page()
    errors=[]
    page.on("pageerror",lambda e: errors.append(str(e)))
    page.goto(BASE+"/control-center/index.html")
    expect(page.get_by_role("heading",name="Data Control Center")).to_be_visible()
    expect(page.locator("#notice")).to_contain_text("Catalogue data loaded")
    expect(page.locator("#client-imports")).to_contain_text("No client imports staged")
    expect(page.locator("#evidence-audit")).to_contain_text("Needs review")
    expect(page.locator("#evidence-audit")).to_contain_text("195")
    expect(page.locator("#metrics .metric")).to_have_count(8)
    expect(page.locator("#metrics")).to_contain_text("478")
    expect(page.locator("#years .barrow")).to_have_count(15)
    expect(page.locator("#gaps")).to_contain_text("Unknown")
    expect(page.locator("#gaps")).to_contain_text("No verified fitment")
    page.locator("#query").fill("Baleno")
    page.get_by_role("button",name="Search",exact=True).click()
    expect(page.locator("#results")).to_contain_text("Baleno")
    page.get_by_role("button",name="Inspect").click()
    expect(page.locator("#details")).to_contain_text("Variant observations")
    expect(page.locator("#details")).to_contain_text("Delta")
    page.locator("#query").fill("Magnite")
    page.get_by_role("button",name="Search",exact=True).click()
    expect(page.locator("#results")).to_contain_text("Magnite")
    page.get_by_role("button",name="Inspect").click()
    expect(page.locator("#details")).to_contain_text("HRA0")
    expect(page.locator("#details")).to_contain_text("B4D")
    expect(page.locator("#details")).to_contain_text("SUPPORTED")
    page.locator("#query").fill("XUV 3XO")
    page.get_by_role("button",name="Search",exact=True).click()
    expect(page.locator("#results")).to_contain_text("XUV 3XO")
    page.get_by_role("button",name="Inspect").click()
    expect(page.locator("#details")).to_contain_text("AutoSHIFT+")
    expect(page.locator("#details")).to_contain_text("Not supplied")
    page.get_by_role("button",name="Components",exact=True).click()
    page.locator("#query").fill("Windshield")
    page.get_by_role("button",name="Search",exact=True).click()
    expect(page.locator("#results")).to_contain_text("Windscreen")
    expect(page.locator("#results")).to_contain_text("Generic only")
    page.get_by_role("button",name="OEM references",exact=True).click()
    page.locator("#query").fill("16510M86J00")
    page.get_by_role("button",name="Search",exact=True).click()
    expect(page.locator("#results")).to_contain_text("16510M86J00")
    expect(page.locator("#results")).to_contain_text("Reference only")
    page.get_by_role("button",name="Refresh data").click()
    expect(page.locator("#notice")).to_contain_text("Catalogue data loaded")
    page.set_viewport_size({"width":390,"height":844})
    assert page.evaluate("document.documentElement.scrollWidth <= window.innerWidth"), "Mobile horizontal page overflow"
    expect(page.get_by_role("heading",name="Data Control Center")).to_be_visible()
    assert not errors, errors
    browser.close()
print("PASS: authenticated dashboard, live metrics, history, search, model evidence, aliases, OEM labels, refresh and mobile viewport")
