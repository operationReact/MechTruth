\set ON_ERROR_STOP on
DO $$ BEGIN
 IF (SELECT count(*) FROM catalogue.oem_reference_discovery) <> 16 THEN RAISE EXCEPTION 'Missing reference records'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.oem_reference_discovery WHERE fitment_status<>'REFERENCE_ONLY') THEN RAISE EXCEPTION 'Reference promoted as fitment'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.spare_part) OR EXISTS(SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected publication'; END IF;
END $$;
BEGIN;
DO $$ DECLARE sid bigint; rid bigint; cid bigint; iid bigint; BEGIN
 SELECT id INTO cid FROM catalogue.component_master WHERE code='LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER';
 INSERT INTO catalogue.data_source(code,name) VALUES ('TEST_V7','Synthetic CI only') RETURNING id INTO sid;
 INSERT INTO catalogue.source_record(source_id,external_key,payload) VALUES(sid,'fixture','{}') RETURNING id INTO rid;
 BEGIN
 INSERT INTO catalogue.part_intake(source_record_id,manufacturer_name,part_number,part_name,component_id,kind) VALUES(rid,'Fixture','TEST-1','Fixture',cid,'UNKNOWN');
 RAISE EXCEPTION 'Pending source allowed';
 EXCEPTION WHEN check_violation THEN NULL; END;
 UPDATE catalogue.data_source SET permission_status='APPROVED',permission_reference='Synthetic CI permission' WHERE id=sid;
 BEGIN
 INSERT INTO catalogue.part_intake(source_record_id,manufacturer_name,part_number,part_name,component_id,kind,decision) VALUES(rid,'Fixture','TEST-1','Fixture',cid,'UNKNOWN','ACCEPTED_FOR_CURATION');
 RAISE EXCEPTION 'Direct approval permitted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO catalogue.part_intake(source_record_id,manufacturer_name,part_number,part_name,component_id,kind) VALUES(rid,'Fixture','TEST-1','Fixture',cid,'UNKNOWN') RETURNING id INTO iid;
 BEGIN
 UPDATE catalogue.part_intake SET decision='ACCEPTED_FOR_CURATION',review_note='self-review' WHERE id=iid;
 RAISE EXCEPTION 'Self-review allowed';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
 INSERT INTO catalogue.part_intake(source_record_id,manufacturer_name,part_number,part_name,component_id,kind) VALUES(rid,'Fixture','TEST-1','Fixture',cid,'UNKNOWN');
 RAISE EXCEPTION 'Duplicate allowed';
 EXCEPTION WHEN unique_violation THEN NULL; END;
 IF EXISTS(SELECT 1 FROM catalogue.spare_part) THEN RAISE EXCEPTION 'Intake published a part'; END IF;
END $$;
ROLLBACK;
SELECT count(*) AS oem_reference_count FROM catalogue.oem_part_reference;
SELECT component_code,count(*) AS references FROM catalogue.oem_reference_discovery GROUP BY component_code ORDER BY component_code;
