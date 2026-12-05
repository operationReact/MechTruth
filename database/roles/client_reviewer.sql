-- Internal review operator, not the catalogue reader. Assign distinct named LOGINs separately.
DO $$ BEGIN IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='mechtruth_client_reviewer') THEN
 CREATE ROLE mechtruth_client_reviewer NOLOGIN; END IF; END $$;
GRANT USAGE ON SCHEMA client_intake,catalogue TO mechtruth_client_reviewer;
GRANT SELECT ON client_intake.review_worklist,client_intake.identity_hint,client_intake.reconciliation,client_intake.grouped_name_candidate TO mechtruth_client_reviewer;
GRANT SELECT ON catalogue.manufacturer,catalogue.vehicle_model TO mechtruth_client_reviewer;
GRANT INSERT(batch_id,source_id,token_order,decision,model_id,proposed_brand,proposed_model,evidence_note) ON client_intake.identity_review TO mechtruth_client_reviewer;
GRANT USAGE ON SEQUENCE client_intake.identity_review_id_seq TO mechtruth_client_reviewer;
