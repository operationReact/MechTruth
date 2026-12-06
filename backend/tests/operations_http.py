import base64, json, time, uuid
from urllib.request import Request,build_opener,HTTPCookieProcessor,urlopen
from urllib.error import HTTPError
from http.cookiejar import CookieJar
BASE="http://127.0.0.1:8080"
P="/api/v1/ops"
for _ in range(50):
    try:
        if json.load(urlopen(BASE+"/health",timeout=2))["status"]=="UP": break
    except OSError: time.sleep(1)
else: raise RuntimeError("Operations not ready")
class Client:
    def __init__(self,name):
        self.opener=build_opener(HTTPCookieProcessor(CookieJar()))
        self.auth="Basic "+base64.b64encode((name+":ci-ops-password").encode()).decode()
        self.csrf=self.call("/csrf")
    def call(self,path,body=None,status=200,csrf=True):
        headers={"Authorization":self.auth}
        if body is not None:
            headers["Content-Type"]="application/json"
            if csrf: headers[self.csrf["header"]]=self.csrf["token"]
        req=Request(BASE+P+path,headers=headers,data=None if body is None else json.dumps(body).encode())
        try:
            with self.opener.open(req,timeout=10) as r:
                assert r.status==status,(path,r.status,status)
                return json.load(r)
        except HTTPError as e:
            assert e.code==status,(path,e.code,status,e.read())
            return None
try:
    urlopen(BASE+P+"/bookings",timeout=5)
    raise AssertionError("Anonymous operations access")
except HTTPError as e: assert e.code==401
owner,other,tech,wrong,dispatch=[Client(n) for n in ["ci-owner","ci-other","ci-tech","ci-othertech","ci-dispatch"]]
owner.call("/vehicles",{"reportedVehicle":"Synthetic car"},403,csrf=False)
v=owner.call("/vehicles",{"reportedVehicle":"Synthetic car","reportedYear":2022})["id"]
assert len(owner.call("/vehicles"))==1 and other.call("/vehicles")==[]
req={"vehicleId":v,"requestKey":str(uuid.uuid4()),"serviceType":"SERVICING","issueDescription":"Synthetic service request"}
other.call("/bookings",req,403)
b=owner.call("/bookings",req)["id"]
assert owner.call("/bookings",req)["id"]==b
assert other.call("/bookings")==[] and tech.call("/bookings")==[]
other.call(f"/bookings/{b}/events",status=403)
owner.call("/technicians",status=403)
tid=next(x["id"] for x in dispatch.call("/technicians") if x["display_name"]=="CI Assigned Technician")
path=f"/bookings/{b}/transition"
owner.call(path,{"expectedVersion":0,"nextStatus":"ASSIGNED","technicianId":tid,"note":"Forbidden"},403)
assert dispatch.call(path,{"expectedVersion":0,"nextStatus":"ASSIGNED","technicianId":tid,"note":"Assigned"})["version"]==1
assert len(tech.call("/bookings"))==1 and wrong.call("/bookings")==[]
wrong.call(path,{"expectedVersion":1,"nextStatus":"PICKED_UP","note":"Wrong technician"},403)
tech.call(path,{"expectedVersion":0,"nextStatus":"PICKED_UP","note":"Stale"},409)
assert tech.call(path,{"expectedVersion":1,"nextStatus":"PICKED_UP","note":"Collected"})["version"]==2
assert tech.call(path,{"expectedVersion":2,"nextStatus":"INSPECTING","note":"Inspecting"})["version"]==3
tech.call(path,{"expectedVersion":3,"nextStatus":"ESTIMATE_PENDING","note":"Skip inspection report"},403)
assert len(owner.call(f"/bookings/{b}/events"))==4
req=Request(BASE+"/api/v1/catalogue/summary",headers={"Authorization":owner.auth})
try:
    owner.opener.open(req,timeout=5)
    raise AssertionError("Operations account accessed catalogue")
except HTTPError as e: assert e.code==403
print("PASS: authenticated operations, CSRF, ownership, assignment, version checks, role and service isolation")
