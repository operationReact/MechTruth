from playwright.sync_api import sync_playwright, expect
from urllib.request import urlopen
from urllib.error import HTTPError
BASE="http://127.0.0.1:8080"
try:
    urlopen(BASE+"/vehicle-explorer/index.html",timeout=5)
    raise AssertionError("Unauthenticated explorer")
except HTTPError as e:
    assert e.code==401
with sync_playwright() as p:
    browser=p.chromium.launch()
    context=browser.new_context(http_credentials={"username":"ci-reader","password":"ci-api-password"},viewport={"width":1280,"height":900})
    page=context.new_page()
    errors=[]
    page.on("pageerror",lambda e: errors.append(str(e)))
    page.goto(BASE+"/vehicle-explorer/index.html")
    expect(page.locator("#selection-status")).to_contain_text("Choose a manufacturer to begin")
    page.locator("#manufacturer").select_option(label="Nissan")
    expect(page.locator("#model")).to_be_enabled()
    page.locator("#model").select_option(label="Magnite")
    page.locator("#inspect").click()
    expect(page.locator("#vehicle-name")).to_have_text("Nissan Magnite")
    expect(page.locator("#evidence")).to_contain_text("SUPPORTED")
    page.get_by_role("button",name="Powertrains",exact=True).click()
    expect(page.locator("#evidence")).to_contain_text("HRA0")
    expect(page.locator("#evidence")).to_contain_text("B4D")
    page.get_by_role("button",name="Component library").click()
    page.locator("#component-q").fill("Windshield")
    page.locator("#find-component").click()
    expect(page.locator("#evidence")).to_contain_text("Windscreen")
    expect(page.locator("#evidence")).to_contain_text("Generic only")
    page.locator("#manufacturer").select_option(label="Skoda")
    expect(page.locator("#profile")).to_be_hidden()
    expect(page.locator("#model")).to_be_enabled()
    page.locator("#model").select_option(label="Kodiaq")
    page.locator("#inspect").click()
    expect(page.locator("#vehicle-name")).to_have_text("Skoda Kodiaq")
    page.get_by_role("button",name="Offered variants").click()
    expect(page.locator("#evidence")).to_contain_text("Sportline")
    expect(page.locator("#evidence")).to_contain_text("Selection L&K")
    page.set_viewport_size({"width":390,"height":844})
    assert page.evaluate("document.documentElement.scrollWidth <= window.innerWidth"), "Mobile overflow"
    assert not errors,errors
    browser.close()
print("PASS: private vehicle explorer, vehicle switching, real powertrains and trims, generic component search, mobile")
