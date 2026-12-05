\set ON_ERROR_STOP on
BEGIN;
INSERT INTO client_intake.import_batch(source_sha256,extract_sha256,source_filename,source_sheet,raw_object_key,row_count)
VALUES(repeat('c',64),repeat('d',64),'fixture.xlsx','Master_Car_Database','fixture',3);
INSERT INTO client_intake.vehicle_row(batch_id,source_id,sheet_row,brand,model_label,launch_year,end_year,source_status,raw_cells)
SELECT b.id,v.sid,v.rownum,'Maruti Suzuki',v.label,v.launch,v.ended,v.status,'["fixture",null,null,null,null,null,null,null,null,null,null,null,null,null,null]'::jsonb
FROM client_intake.import_batch b CROSS JOIN (VALUES
('FIX-A',5,'Swift',2005,NULL::integer,'Active'),
('FIX-B',6,'Swift / Baleno / Unknown fixture',2015,NULL::integer,'Active'),
('FIX-C',7,'Legacy',1990,2009,'Discontinued')) v(sid,rownum,label,launch,ended,status)
WHERE b.source_sha256=repeat('c',64);
DO $$ DECLARE bid bigint; mid bigint; BEGIN
 SELECT id INTO bid FROM client_intake.import_batch WHERE source_sha256=repeat('c',64);
 SELECT existing_model_id INTO mid FROM client_intake.identity_hint WHERE batch_id=bid AND source_id='FIX-A';
 IF NOT EXISTS(SELECT 1 FROM catalogue.client_review_summary WHERE batch_id=bid AND identity_candidates=4 AND existing_identity_hints=3 AND pending_candidates=4 AND reviewed_candidates=0) THEN RAISE EXCEPTION 'Incorrect review counts'; END IF;
 INSERT INTO client_intake.identity_review(batch_id,source_id,token_order,decision,model_id,evidence_note) VALUES(bid,'FIX-A',0,'LINK_EXISTING',mid,'Synthetic review evidence');
 IF NOT EXISTS(SELECT 1 FROM catalogue.client_review_summary WHERE batch_id=bid AND reviewed_candidates=1 AND pending_candidates=3 AND audit_events=1) THEN RAISE EXCEPTION 'Review not reflected'; END IF;
 BEGIN
 INSERT INTO client_intake.identity_review(batch_id,source_id,token_order,decision,evidence_note) VALUES(bid,'FIX-C',0,'DEFER','Synthetic invalid candidate');
 RAISE EXCEPTION 'Out of scope accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
 UPDATE client_intake.identity_review SET evidence_note='Changed evidence' WHERE batch_id=bid;
 RAISE EXCEPTION 'Mutable review'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO client_intake.identity_review(batch_id,source_id,token_order,decision,evidence_note) VALUES(bid,'FIX-A',0,'DEFER','Synthetic followup evidence');
 IF NOT EXISTS(SELECT 1 FROM catalogue.client_review_summary WHERE batch_id=bid AND reviewed_candidates=0 AND pending_candidates=4 AND audit_events=2) THEN RAISE EXCEPTION 'Latest event not reflected'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.vehicle_model WHERE name='Unknown fixture') THEN RAISE EXCEPTION 'Unintended publication'; END IF;
END $$;
ROLLBACK;
