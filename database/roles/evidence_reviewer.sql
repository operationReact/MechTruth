-- Named reviewer LOGINs must be provisioned separately. No write access to source observations.
DO $$ BEGIN IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='mechtruth_evidence_reviewer') THEN CREATE ROLE mechtruth_evidence_reviewer NOLOGIN; END IF; END $$;
GRANT USAGE ON SCHEMA catalogue TO mechtruth_evidence_reviewer;
GRANT SELECT ON catalogue.market_evidence_worklist,catalogue.vehicle_market_observation TO mechtruth_evidence_reviewer;
GRANT INSERT(observation_id,source_url_snapshot,decision,evidence_note) ON catalogue.market_evidence_audit TO mechtruth_evidence_reviewer;
GRANT USAGE ON SEQUENCE catalogue.market_evidence_audit_id_seq TO mechtruth_evidence_reviewer;
