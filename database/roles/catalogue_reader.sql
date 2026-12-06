-- Run once with a privileged migration identity after V7.
-- Create LOGIN identity separately and assign its password via secret management.
-- Do not grant this group role to the migration owner.
DO $$ BEGIN
 IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='mechtruth_catalogue_reader') THEN
    CREATE ROLE mechtruth_catalogue_reader NOLOGIN;
 END IF;
END $$;
GRANT USAGE ON SCHEMA catalogue TO mechtruth_catalogue_reader;
GRANT SELECT ON catalogue.manufacturer,catalogue.vehicle_model,catalogue.vehicle_market_observation,
 catalogue.variant_observation,catalogue.component_category,catalogue.component_master,catalogue.component_alias,
 catalogue.component_browse,catalogue.oem_reference_discovery,catalogue.verified_fitment_candidates,
 catalogue.india_observation_year_coverage TO mechtruth_catalogue_reader;

GRANT SELECT ON catalogue.client_review_summary TO mechtruth_catalogue_reader;

GRANT SELECT ON catalogue.market_evidence_audit_summary TO mechtruth_catalogue_reader;

GRANT SELECT ON catalogue.market_evidence_worklist,catalogue.powertrain_discovery TO mechtruth_catalogue_reader;
