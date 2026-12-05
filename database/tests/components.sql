\set ON_ERROR_STOP on
DO $$ BEGIN
 IF (SELECT count(*) FROM catalogue.component_category WHERE parent_id IS NULL) <> 22 THEN RAISE EXCEPTION 'Missing root systems'; END IF;
 IF (SELECT count(*) FROM catalogue.component_category WHERE parent_id IS NOT NULL) <> 50 THEN RAISE EXCEPTION 'Missing subcategories'; END IF;
 IF (SELECT count(*) FROM catalogue.component_master) <> 478 THEN RAISE EXCEPTION 'Missing component definitions'; END IF;
 IF (SELECT count(*) FROM catalogue.component_alias) <> 13 THEN RAISE EXCEPTION 'Missing aliases'; END IF;
 IF (SELECT count(*) FROM catalogue.component_browse) <> 478 THEN RAISE EXCEPTION 'Incomplete browse hierarchy'; END IF;
 IF (SELECT count(DISTINCT system_code) FROM catalogue.component_browse) <> 22 THEN RAISE EXCEPTION 'Uncovered system'; END IF;
 IF EXISTS (SELECT 1 FROM catalogue.component_browse WHERE system_code IN ('BRAKES','STEERING','SUSPENSION','SAFETY','EV','WHEELS','FUEL') AND NOT safety_critical) THEN RAISE EXCEPTION 'Safety classification missing'; END IF;
 IF EXISTS (SELECT 1 FROM catalogue.spare_part) OR EXISTS (SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected part records'; END IF;
END $$;
SELECT count(*) AS component_definitions FROM catalogue.component_master;
SELECT count(*) AS assembly_groups FROM catalogue.component_category WHERE parent_id IS NOT NULL;
SELECT system_code,count(*) AS components FROM catalogue.component_browse GROUP BY system_code ORDER BY system_code;
