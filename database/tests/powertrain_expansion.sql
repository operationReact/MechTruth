\set ON_ERROR_STOP on
DO $$ BEGIN
 IF (SELECT count(*) FROM catalogue.powertrain_discovery WHERE audit_status='SUPPORTED' AND status='OBSERVATION_ONLY')<>15 THEN RAISE EXCEPTION 'Incorrect expanded powertrain count'; END IF;
 IF (SELECT count(*) FROM catalogue.powertrain_observation WHERE engine_code IS NULL)<>11 THEN RAISE EXCEPTION 'Engine codes not preserved as unknown'; END IF;
 IF NOT EXISTS(SELECT 1 FROM catalogue.market_evidence_audit_summary WHERE total_observations=195 AND supported=27 AND needs_review=168) THEN RAISE EXCEPTION 'Incorrect expanded audit counts'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.vehicle_configuration WHERE status='VERIFIED') OR EXISTS(SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected verified repair data'; END IF;
END $$;
SELECT * FROM catalogue.market_evidence_audit_summary;
SELECT count(*) AS powertrain_observations FROM catalogue.powertrain_observation;
