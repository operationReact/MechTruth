"""HTTP integration checks against an actual V7 PostgreSQL database. CI fixtures only."""
import base64
import json
import time
from urllib.request import Request, urlopen
from urllib.error import HTTPError

BASE = "http://127.0.0.1:8080"
AUTH = "Basic " + base64.b64encode(b"ci-reader:ci-api-password").decode()

def get(path, status=200, auth=True, method="GET"):
    req = Request(BASE+path, headers={"Authorization":AUTH} if auth else {}, method=method)
    try:
        with urlopen(req, timeout=10) as r:
            assert r.status == status, (path,r.status,status)
            return json.load(r)
    except HTTPError as e:
        assert e.code == status, (path,e.code,status,e.read())
        return None

for attempt in range(40):
    try:
        if get("/health",auth=False)["status"] == "UP":
            break
    except (OSError, AssertionError):
        time.sleep(1)
else:
    raise RuntimeError("API failed readiness")

p = "/api/v1/catalogue"
get(p+"/summary",401,auth=False)
s = get(p+"/summary")
get(p+"/summary",403,method="POST")
assert s["manufacturers"] >= 10 and s["model_families"] >= 87
assert s["generic_components"] == 478 and s["oem_references"] == 16
assert s["verified_fitment_candidates"] == 0 and s["years_with_evidence"] == 15
assert get(p+"/manufacturers?limit=1")["hasMore"] is True
assert len(get(p+"/manufacturers?limit=1")["items"]) == 1
assert get(p+"/manufacturers?limit=101",400) is None
assert get(p+"/models?observedYear=1900",400) is None
makers = get(p+"/manufacturers?q=Maruti")["items"]
assert len(makers)==1
models = get(p+"/models?manufacturerId="+str(makers[0]["id"])+"&q=Baleno")["items"]
assert len(models)==1 and models[0]["status"]=="MARKET_DISCOVERY"
id = str(models[0]["id"])
assert get(p+"/models/"+id+"/observations")["items"][0]["status"]=="NOT_PRODUCTION_MODEL_YEAR"
variants = get(p+"/models/"+id+"/variants")["items"]
assert len(variants)==9 and all(x["status"]=="OBSERVATION_ONLY" for x in variants)
assert get(p+"/models/9999999/variants",404) is None
assert len(get(p+"/systems")["items"])==22
parts=get(p+"/components?system=BRAKES&limit=100")["items"]
assert len(parts)==28 and all(x["safety_critical"] and x["applicability"]=="GENERIC_NOT_VEHICLE_SPECIFIC" for x in parts)
assert get(p+"/components?q=Windshield")["items"][0]["component_name"]=="Windscreen"
assert get(p+"/components?q=xx%27%20OR%201%3D1--")["items"]==[]
refs=get(p+"/oem-references?q=16510M86J00")["items"]
assert len(refs)==1 and refs[0]["fitment_status"]=="REFERENCE_ONLY"
assert get(p+"/client-imports")["items"] == []
get(p+"/client-imports",401,auth=False)
audit=get(p+"/evidence-audit")
assert audit["total_observations"]==195 and audit["needs_review"]==146 and audit["supported"]==42 and audit["partial"]==1 and audit["unreachable"]==6
get(p+"/evidence-audit",401,auth=False)
nissan=get(p+"/models?q=Magnite")["items"]
assert len(nissan)==1
nid=str(nissan[0]["id"])
profile=get(p+"/models/"+nid+"/profile")
assert profile["name"]=="Magnite" and profile["powertrain_observations"]==4 and profile["applicability"]=="DISCOVERY_ONLY"
get(p+"/models/"+nid+"/profile",401,auth=False)
get(p+"/models/9999999/profile",404)
pairs=get(p+"/models/"+nid+"/powertrains")["items"]
assert len(pairs)==4 and {x["engine_code"] for x in pairs}=={"B4D","HRA0"}
assert all(x["audit_status"]=="SUPPORTED" and x["status"]=="OBSERVATION_ONLY" for x in pairs)
assert get(p+"/models/"+nid+"/observations")["items"][0]["audit_status"]=="SUPPORTED"
xuv=get(p+"/models?q=XUV%203XO")["items"]
assert len(xuv)==1
xp=get(p+"/models/"+str(xuv[0]["id"])+"/powertrains")["items"]
assert len(xp)==6 and all(x["engine_code"] is None and x["audit_status"]=="SUPPORTED" for x in xp)
kodiaq=get(p+"/models?q=Kodiaq")["items"]
assert len(kodiaq)==1
kt=get(p+"/models/"+str(kodiaq[0]["id"])+"/variants")["items"]
assert len(kt)==2 and {x["trim_name"] for x in kt}=={"Sportline","Selection L&K"}
years=get(p+"/coverage")
assert len(years)==15 and all(x["evidence_records"]>0 and x["status"]=="EVIDENCE_ONLY" for x in years)
print("PASS: live HTTP catalogue, auth, write denial, pagination, filters, aliases, evidence labels, and coverage")
