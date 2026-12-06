\set ON_ERROR_STOP on
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM catalogue.market_evidence_audit_summary WHERE total_observations=195 AND supported=42 AND partial=1 AND unreachable=6 AND needs_review=146 AND unsupported=0) THEN RAISE EXCEPTION 'Incorrect V14 review totals'; END IF;
 IF (SELECT count(*) FROM catalogue.powertrain_observation)<>19 THEN RAISE EXCEPTION 'Wrong powertrain total'; END IF;
 IF (SELECT count(*) FROM catalogue.variant_observation)<>36 THEN RAISE EXCEPTION 'Wrong offered trim total'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.vehicle_configuration WHERE status='VERIFIED') OR EXISTS(SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected repair-ready publication'; END IF;
END $$;
SELECT * FROM catalogue.market_evidence_audit_summary;
SELECT count(*) AS variant_observations FROM catalogue.variant_observation;
SELECT count(*) AS powertrain_observations FROM catalogue.powertrain_observation;
