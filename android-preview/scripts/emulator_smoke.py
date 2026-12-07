"""Test the installed APK, not the separately hosted web build."""
import json, subprocess, time, urllib.request, pathlib
import websocket
PACKAGE="in.mechtruth.preview"
def adb(*args):return subprocess.check_output(["adb",*args])
def eventually(fn, seconds=90):
    last=None
    for _ in range(seconds*2):
        try:
            v=fn()
            if v:return v
        except Exception as e:last=e
        time.sleep(.5)
    raise AssertionError(f"Installed-app condition failed: {last}")
adb("install","-r","dist/MechTruth-Mock-Preview.apk")
adb("shell","am","start","-n",PACKAGE+"/.MainActivity")
pid=eventually(lambda:adb("shell","pidof",PACKAGE).decode().strip())
adb("forward","tcp:9222","localabstract:webview_devtools_remote_"+pid)
def target():
    with urllib.request.urlopen("http://127.0.0.1:9222/json",timeout=3) as f:
        return next((v for v in json.load(f) if "appassets.androidplatform.net" in v.get("url","")),None)
t=eventually(target)
ws=websocket.create_connection(t["webSocketDebuggerUrl"],timeout=10,suppress_origin=True)
seq=0
def evaluate(expression):
    global seq
    seq+=1
    ws.send(json.dumps({"id":seq,"method":"Runtime.evaluate","params":{"expression":expression,"returnByValue":True,"awaitPromise":True}}))
    while True:
        result=json.loads(ws.recv())
        if result.get("id")==seq:
            if "error" in result or "exceptionDetails" in result.get("result",{}):raise AssertionError(result)
            return result["result"]["result"].get("value")
def screenshot(name):
    pathlib.Path("dist/"+name+".png").write_bytes(adb("exec-out","screencap","-p"))
assert eventually(lambda:evaluate("document.querySelector('main h1')?.textContent?.includes('Clarity for every drive')"))
assert eventually(lambda:evaluate("getComputedStyle(document.querySelector('.topbar')).display==='flex' && getComputedStyle(document.querySelector('.sidebar')).display==='none' && getComputedStyle(document.querySelector('.mobile-nav')).display==='flex' && getComputedStyle(document.querySelector('.hero')).backgroundColor==='rgb(0, 75, 71)'"))
assert evaluate("document.querySelector('.logo-plate img').complete && document.querySelector('.logo-plate img').naturalWidth>0")
assert evaluate("document.styleSheets.length>0 && getComputedStyle(document.querySelector('.sr-only')).position==='absolute'")
def theme(value):
    evaluate("(function(){let s=document.querySelector('header select[aria-label=Appearance]');Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype,'value').set.call(s,'"+value+"');s.dispatchEvent(new Event('change',{bubbles:true}));return true})()")
    assert eventually(lambda:evaluate("document.documentElement.dataset.theme==='"+value+"' && localStorage.getItem('mt-theme')==='"+value+"'"),15)
theme("light"); screenshot("android-home-light")
theme("dark"); screenshot("android-home-dark")
assert evaluate("getComputedStyle(document.body).backgroundColor==='rgb(16, 27, 26)'")
evaluate("document.querySelector('.mobile-nav a[href=\"/app/garage/\"]').click();true")
assert eventually(lambda:evaluate("location.pathname==='/app/garage/' && document.querySelector('main h1')?.textContent==='My Garage'"),30)
assert evaluate("document.documentElement.dataset.theme==='dark'")
screenshot("android-garage-dark")
theme("light");screenshot("android-garage-light")
ws.close()
print("Installed Android WebView: CSS, JS, both themes, logo, responsive nav and real navigation passed.")
