\set ON_ERROR_STOP on
DO $$ BEGIN
 IF (SELECT count(*) FROM catalogue.manufacturer) < 10 THEN RAISE EXCEPTION 'Missing manufacturers'; END IF;
 IF (SELECT count(*) FROM catalogue.vehicle_market_observation) < 146 THEN RAISE EXCEPTION 'Missing historical observations'; END IF;
 IF (SELECT count(*) FROM catalogue.variant_observation) <> 19 THEN RAISE EXCEPTION 'Missing trim/fuel combinations'; END IF;
 IF (SELECT count(*) FROM catalogue.india_observation_year_coverage) <> 15 THEN RAISE EXCEPTION 'Missing coverage years'; END IF;
 IF EXISTS (SELECT 1 FROM catalogue.india_observation_year_coverage WHERE evidence_records=0) THEN RAISE EXCEPTION 'No evidence for one or more years'; END IF;
 IF EXISTS (SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unverified fitment promoted'; END IF;
END $$;
SELECT count(*) AS manufacturers FROM catalogue.manufacturer;
SELECT count(*) AS models FROM catalogue.vehicle_model;
SELECT count(*) AS market_observations FROM catalogue.vehicle_market_observation;
SELECT count(*) AS variant_observations FROM catalogue.variant_observation;
SELECT * FROM catalogue.india_observation_year_coverage ORDER BY year;
