\set ON_ERROR_STOP on
DO $$ BEGIN
 IF (SELECT count(*) FROM catalogue.manufacturer)<>17 THEN RAISE EXCEPTION 'Missing manufacturer expansion'; END IF;
 IF (SELECT count(*) FROM catalogue.vehicle_model)<>127 THEN RAISE EXCEPTION 'Wrong model expansion count'; END IF;
 IF (SELECT count(*) FROM catalogue.vehicle_market_observation)<>191 THEN RAISE EXCEPTION 'Wrong observation expansion count'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected fitment publication'; END IF;
END $$;
SELECT count(*) AS model_families FROM catalogue.vehicle_model;
SELECT count(*) AS manufacturers FROM catalogue.manufacturer;
SELECT count(*) AS market_observations FROM catalogue.vehicle_market_observation;
