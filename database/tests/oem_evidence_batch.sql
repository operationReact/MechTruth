\set ON_ERROR_STOP on
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM catalogue.market_evidence_audit_summary WHERE total_observations>=191 AND supported>=23) THEN RAISE EXCEPTION 'Incorrect source audit totals'; END IF;
 IF (SELECT count(*) FROM catalogue.powertrain_discovery WHERE audit_status='SUPPORTED' AND status='OBSERVATION_ONLY' AND engine_code IN ('B4D','HRA0'))<>4 THEN RAISE EXCEPTION 'Wrong powertrain count'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.vehicle_configuration WHERE status='VERIFIED') OR EXISTS(SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected verified fitment or configuration'; END IF;
END $$;
SELECT * FROM catalogue.market_evidence_audit_summary;
SELECT engine_code,transmission_label,audit_status FROM catalogue.powertrain_discovery ORDER BY engine_code,transmission_label;
