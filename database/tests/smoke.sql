\set ON_ERROR_STOP on
DO $$ BEGIN
 IF (SELECT count(*) FROM catalogue.component_category WHERE parent_id IS NULL) <> 22 THEN RAISE EXCEPTION 'Missing taxonomy'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected verified seed data'; END IF;
END $$;
BEGIN;
DO $$ BEGIN
 BEGIN
 INSERT INTO catalogue.data_source(code,name,permission_status) VALUES ('test','test','APPROVED');
 RAISE EXCEPTION 'Approval without evidence permitted';
 EXCEPTION WHEN check_violation THEN NULL; END;
END $$;
ROLLBACK;
