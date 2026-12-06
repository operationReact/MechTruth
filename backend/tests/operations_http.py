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

# Complete a synthetic booking through actual HTTP calls, preserving all authorization boundaries.
from datetime import datetime,timedelta,timezone
expiry=(datetime.now(timezone.utc)+timedelta(days=1)).isoformat()
p=f"/bookings/{b}"
other.call(p+"/detail",status=403)
i=tech.call(p+"/inspection",{"expectedVersion":3,"odometerKm":100,"findings":"Synthetic inspection"})["id"]
quote={"expectedVersion":4,"inspectionId":i,"workshopLabel":"Fixture workshop","expiresAt":expiry,"linesJson":json.dumps([{"description":"Fixture part","kind":"PART","workshop_amount_paise":300000,"offered_amount_paise":250000}])}
q=tech.call(p+"/quotation",quote)["id"]
d=owner.call(p+"/detail")
assert d["quotations"][0]["offered_total_paise"]==250000
tech.call(p+"/repair-start",{"expectedVersion":5,"quotationId":q},400)
other.call(p+"/quotation-decision",{"expectedVersion":5,"targetId":q,"decision":"APPROVED","amountPaise":250000},403)
owner.call(p+"/quotation-decision",{"expectedVersion":5,"targetId":q,"decision":"APPROVED","amountPaise":250000})
tech.call(p+"/repair-start",{"expectedVersion":6,"quotationId":q})
change=tech.call(p+"/change-order",{"expectedVersion":7,"description":"Synthetic additional work","amountPaise":10000,"expiresAt":expiry})["id"]
tech.call(p+"/repair-completion",{"expectedVersion":8,"note":"Unapproved additional work"},400)
owner.call(p+"/change-decision",{"expectedVersion":8,"targetId":change,"decision":"APPROVED","amountPaise":10000})
r=tech.call(p+"/repair-completion",{"expectedVersion":9,"note":"Synthetic repair completed"})["id"]
wrong.call(p+"/quality-check",{"expectedVersion":10,"completionId":r,"result":"PASS","findings":"Not assigned"},403)
inspector=next(x["id"] for x in dispatch.call("/technicians") if x["display_name"]=="CI Other Technician")
dispatch.call(p+"/quality-assignment",{"expectedVersion":10,"inspectorId":inspector})
assert wrong.call("/quality-queue")[0]["booking_id"]==b
assert wrong.call(p+"/detail")["status"]=="QUALITY_PENDING"
wrong.call(p+"/quality-check",{"expectedVersion":11,"completionId":r,"result":"PASS","findings":"Synthetic check passed"})
assert wrong.call("/quality-queue")==[]
wrong.call(p+"/detail",status=403)
tech.call(p+"/final-charge",{"expectedVersion":12,"finalAmountPaise":260001},400)
tech.call(p+"/final-charge",{"expectedVersion":12,"finalAmountPaise":260000})
tech.call(p+"/return",{"expectedVersion":13,"odometerKm":102,"note":"Synthetic vehicle returned"})
other.call(p+"/return-ack",{"expectedVersion":14},403)
owner.call(p+"/return-ack",{"expectedVersion":14})
d=owner.call(p+"/detail")
assert d["status"]=="COMPLETED" and d["version"]==15 and d["final_charge"]["final_amount_paise"]==260000
assert len(owner.call(p+"/events"))==16
print("PASS: full authenticated booking-to-return flow, quotation and change approval, assigned quality review, charge cap and owner closure")
