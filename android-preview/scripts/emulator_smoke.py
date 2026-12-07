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
    try:
        pathlib.Path("dist/android-failure.png").write_bytes(adb("exec-out","screencap","-p"))
        pathlib.Path("dist/android-logcat.txt").write_bytes(adb("logcat","-d","-t","2000"))
        print(adb("shell","dumpsys","activity","activities").decode()[-4000:])
    except Exception as diagnostic: print(diagnostic)
    raise AssertionError(f"Installed-app condition failed: {last}")
adb("install","-r","dist/MechTruth-Mock-Preview.apk")
adb("shell","am","start","-n",PACKAGE+"/.MainActivity")
def target():
    pid=adb("shell","pidof",PACKAGE).decode().strip().split()[0]
    adb("forward","tcp:9222","localabstract:webview_devtools_remote_"+pid)
    with urllib.request.urlopen("http://127.0.0.1:9222/json",timeout=3) as f:
        return next((v for v in json.load(f) if "appassets.androidplatform.net" in v.get("url","")),None)
def evaluate(expression):
    # WebView may replace its debugging target during its first committed navigation.
    # Refresh the endpoint for every evaluation, rather than retaining a dead socket.
    t=target()
    if not t: raise RuntimeError("WebView target is not available")
    with websocket.create_connection(t["webSocketDebuggerUrl"],timeout=10,suppress_origin=True) as ws:
        ws.send(json.dumps({"id":1,"method":"Runtime.evaluate","params":{"expression":expression,"returnByValue":True,"awaitPromise":True}}))
        while True:
            result=json.loads(ws.recv())
            if result.get("id")==1:
                if "error" in result or "exceptionDetails" in result.get("result",{}):raise AssertionError(result)
                return result["result"]["result"].get("value")
def screenshot(name):
    pathlib.Path("dist/"+name+".png").write_bytes(adb("exec-out","screencap","-p"))
assert eventually(lambda:evaluate("document.querySelector('.entry-options h2')?.textContent==='Choose your workspace'"))
assert eventually(lambda:evaluate("getComputedStyle(document.querySelector('.topbar')).display==='flex' && getComputedStyle(document.querySelector('.entry-grid')).display==='grid'"))
assert evaluate("document.querySelector('.logo-plate img').complete && document.querySelector('.logo-plate img').naturalWidth>0")
def theme(value):
    evaluate("(function(){let s=document.querySelector('header select[aria-label=Appearance]');Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype,'value').set.call(s,'"+value+"');s.dispatchEvent(new Event('change',{bubbles:true}));return true})()")
    assert eventually(lambda:evaluate("document.documentElement.dataset.theme==='"+value+"' && localStorage.getItem('mt-theme')==='"+value+"'"),15)
def click_link(path):
    evaluate("document.querySelector('a[href="+json.dumps(path)+"]').click();true")
def enter_actor(path,destination,button_text):
    click_link(path)
    assert eventually(lambda:evaluate("document.querySelector('main form')!==null"),30)
    evaluate("Array.from(document.querySelectorAll('main form button')).find(b=>b.textContent.includes("+json.dumps(button_text)+")).click();true")
    assert eventually(lambda:evaluate("location.pathname==="+json.dumps(destination)+" && document.querySelector('main h1')!==null && !/required|loading|restricted/i.test(document.querySelector('main h1').textContent)"),30)
theme("light");screenshot("android-welcome-light")
theme("dark");screenshot("android-welcome-dark")
for path,destination,button in [("/advocate/login/","/advocate/","Enter advocate workspace"),("/fleet/login/","/fleet/","Enter fleet workspace"),("/ops/login/","/ops/","Enter operations workspace")]:
    enter_actor(path,destination,button)
    assert evaluate("document.documentElement.dataset.theme==='dark'")
    screenshot("android-"+destination.strip("/")+"-dark")
    evaluate("document.querySelector('a[aria-label=\\\"Switch user\\\"]').click();true")
    assert eventually(lambda:evaluate("location.pathname==='/welcome/'"),30)
enter_actor("/app/auth/","/app/","Continue to customer")
assert eventually(lambda:evaluate("document.querySelector('main h1')?.textContent?.includes('Clarity for every drive')"))
assert eventually(lambda:evaluate("getComputedStyle(document.querySelector('.sidebar')).display==='none' && getComputedStyle(document.querySelector('.mobile-nav')).display==='flex' && getComputedStyle(document.querySelector('.hero')).backgroundColor==='rgb(0, 75, 71)'"))
theme("light");screenshot("android-home-light")
theme("dark");screenshot("android-home-dark")
click_link("/app/garage/")
assert eventually(lambda:evaluate("location.pathname==='/app/garage/' && document.querySelector('main h1')?.textContent==='My Garage'"),30)
assert evaluate("document.documentElement.dataset.theme==='dark'")
screenshot("android-garage-dark")
print("Installed Android: welcome, four role logins without credentials, theme, styling and navigation passed.")
