"""Private client master-sheet ingestion. Never publishes to canonical tables."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
from collections import Counter

def validate(raw):
    rows=json.loads(raw)
    if not isinstance(rows,list) or not rows or len(rows)>100000:
        raise ValueError("Expected a nonempty bounded master-sheet row array")
    seen=set()
    out=[]
    for i,row in enumerate(rows,5):
        if not isinstance(row,list) or len(row)!=15:
            raise ValueError(f"Invalid field count at sheet row {i}")
        sid,brand,model,generation,launch,end,formula,body,segment,fuel,transmission,engine,power,emissions,status=row
        if not all(isinstance(x,str) and x.strip() for x in (sid,brand,model,generation,body,segment,fuel,transmission,engine,power,emissions,status)):
            raise ValueError(f"Missing field at sheet row {i}")
        if sid in seen: raise ValueError(f"Duplicate source ID at sheet row {i}")
        seen.add(sid)
        if type(launch) is not int or not 1885<=launch<=2026:
            raise ValueError(f"Invalid launch year at sheet row {i}")
        if status=="Active" and end=="Active": end_year=None
        elif status=="Discontinued" and type(end) is int and launch<=end<=2026: end_year=end
        else: raise ValueError(f"Inconsistent status/end year at sheet row {i}")
        if not isinstance(formula,str) or not formula.startswith("="):
            raise ValueError(f"Expected original Years Active formula at sheet row {i}")
        # Do not evaluate a client formula, nor interpret grouped specifications.
        out.append((sid,i,brand,model,launch,end_year,status,row))
    return out

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("extract",type=Path,help="UTF-8 JSON array containing exact 15 master-sheet cells, including formula text")
    ap.add_argument("--source-sha256",required=True)
    ap.add_argument("--extract-sha256",required=True)
    ap.add_argument("--source-filename",required=True)
    ap.add_argument("--raw-object-key",required=True)
    ap.add_argument("--validate-only",action="store_true")
    a=ap.parse_args()
    if not re.fullmatch("[a-f0-9]{64}",a.source_sha256): raise ValueError("Invalid source SHA-256")
    raw=a.extract.read_bytes()
    if hashlib.sha256(raw).hexdigest()!=a.extract_sha256: raise ValueError("Extract checksum mismatch")
    rows=validate(raw)
    result={"rows":len(rows),"brands":len({r[2] for r in rows}),"in_scope_rows":sum(r[4]<=2026 and (r[5] is None or r[5]>=2012) for r in rows)}
    if a.validate_only:
        print(json.dumps(result));return
    import psycopg
    from psycopg.types.json import Jsonb
    with psycopg.connect(os.environ.get("DATABASE_URL", "")) as conn,conn.cursor() as cur:
        cur.execute("INSERT INTO client_intake.import_batch(source_sha256,extract_sha256,source_filename,source_sheet,raw_object_key,row_count) VALUES(%s,%s,%s,%s,%s,%s) ON CONFLICT(source_sha256) DO NOTHING RETURNING id",(a.source_sha256,a.extract_sha256,a.source_filename,"Master_Car_Database",a.raw_object_key,len(rows)))
        b=cur.fetchone()
        if b:
            bid=b[0]
            cur.executemany("INSERT INTO client_intake.vehicle_row(batch_id,source_id,sheet_row,brand,model_label,launch_year,end_year,source_status,raw_cells) VALUES(%s,%s,%s,%s,%s,%s,%s,%s,%s)",[(bid,*r[:-1],Jsonb(r[-1])) for r in rows])
            result["inserted"]=len(rows)
        else:
            cur.execute("SELECT id,extract_sha256,row_count FROM client_intake.import_batch WHERE source_sha256=%s FOR UPDATE",(a.source_sha256,))
            bid,sha,count=cur.fetchone()
            if sha!=a.extract_sha256 or count!=len(rows): raise ValueError("Existing source has different extract")
            result["inserted"]=0
        cur.execute("SELECT staged_rows,staged_brands,in_scope_rows,in_scope_brands,out_of_scope_rows,exact_matches,grouped_review,unmatched_review,publication_status FROM catalogue.client_import_summary WHERE batch_id=%s",(bid,))
        vals=cur.fetchone()
        if vals[0]!=len(rows): raise ValueError("Staging row count mismatch")
        result.update(dict(zip(("staged_rows","staged_brands","in_scope_rows","in_scope_brands","out_of_scope_rows","exact_matches","grouped_review","unmatched_review","publication_status"),vals)))
    print(json.dumps(result))

if __name__=="__main__":main()
