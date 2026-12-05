\set ON_ERROR_STOP on
BEGIN;
INSERT INTO client_intake.import_batch(source_sha256,extract_sha256,source_filename,source_sheet,raw_object_key,row_count)
VALUES(repeat('a',64),repeat('b',64),'synthetic.xlsx','Master_Car_Database','synthetic',4);
INSERT INTO client_intake.vehicle_row(batch_id,source_id,sheet_row,brand,model_label,launch_year,end_year,source_status,raw_cells)
SELECT b.id,v.sid,v.sheet_row,v.brand,v.model,v.launch,v.ended,v.status,'["fixture",null,null,null,null,null,null,null,null,null,null,null,null,null,null]'::jsonb
FROM client_intake.import_batch b CROSS JOIN (VALUES
('FIX-1',5,'Maruti Suzuki','Swift',2005,NULL::integer,'Active'),
('FIX-2',6,'Fixture brand','Alpha / Beta',2014,NULL::integer,'Active'),
('FIX-3',7,'Fixture brand','Gamma',2017,2023,'Discontinued'),
('FIX-4',8,'Fixture brand','Legacy',2000,2011,'Discontinued')
) v(sid,sheet_row,brand,model,launch,ended,status) WHERE b.source_sha256=repeat('a',64);
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM catalogue.client_import_summary WHERE staged_rows=4 AND in_scope_rows=3 AND out_of_scope_rows=1 AND exact_matches=1 AND grouped_review=1 AND unmatched_review=1 AND publication_status='STAGING_ONLY') THEN RAISE EXCEPTION 'Incorrect reconciliation'; END IF;
 IF (SELECT count(*) FROM client_intake.grouped_name_candidate WHERE source_id='FIX-2')<>2 THEN RAISE EXCEPTION 'Wrong grouped hints'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.manufacturer WHERE name='Fixture brand') THEN RAISE EXCEPTION 'Staging published to master'; END IF;
END $$;
ROLLBACK;
