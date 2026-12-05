\set ON_ERROR_STOP on
DO $$ BEGIN
 IF (SELECT count(*) FROM catalogue.manufacturer) < 7 THEN RAISE EXCEPTION 'Missing manufacturers'; END IF;
 IF (SELECT count(*) FROM catalogue.vehicle_model) < 33 THEN RAISE EXCEPTION 'Missing model seed'; END IF;
 IF (SELECT count(*) FROM catalogue.vehicle_market_observation) < 35 THEN RAISE EXCEPTION 'Missing market evidence'; END IF;
 IF (SELECT count(*) FROM catalogue.variant_observation) < 6 THEN RAISE EXCEPTION 'Missing Honda observations'; END IF;
 IF EXISTS (SELECT 1 FROM catalogue.vehicle_configuration WHERE status='VERIFIED') OR EXISTS (SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unverified repair data promoted'; END IF;
END $$;
SELECT count(*) AS manufacturers FROM catalogue.manufacturer;
SELECT count(*) AS models FROM catalogue.vehicle_model;
SELECT * FROM catalogue.market_discovery_counts ORDER BY observed_year;
SELECT count(*) AS variant_observations FROM catalogue.variant_observation;
