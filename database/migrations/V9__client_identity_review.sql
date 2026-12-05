-- Private review worklist: existing identity hints are not vehicle configurations.
CREATE VIEW client_intake.identity_hint AS
SELECT r.batch_id,r.source_id,0::bigint AS token_order,r.model_label AS candidate_name,
 r.candidate_model_id AS existing_model_id
FROM client_intake.reconciliation r WHERE r.in_scope AND NOT r.grouped_name
UNION ALL
SELECT g.batch_id,g.source_id,g.token_order,g.candidate_name,
 (SELECT CASE WHEN count(*)=1 THEN min(v.id) END FROM catalogue.vehicle_model v
 JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id
 WHERE lower(btrim(m.name))=lower(btrim(r.brand)) AND lower(btrim(v.name))=lower(btrim(g.candidate_name)))
FROM client_intake.grouped_name_candidate g JOIN client_intake.reconciliation r USING(batch_id,source_id);
CREATE TABLE client_intake.identity_review (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 batch_id bigint NOT NULL,
 source_id text NOT NULL,
 token_order bigint NOT NULL CHECK(token_order>=0),
 decision text NOT NULL CHECK(decision IN ('LINK_EXISTING','PROPOSE_NEW','DEFER','REJECT')),
 model_id bigint REFERENCES catalogue.vehicle_model,
 proposed_brand text,
 proposed_model text,
 evidence_note text NOT NULL CHECK(length(btrim(evidence_note)) BETWEEN 10 AND 2000),
 reviewed_by name NOT NULL DEFAULT session_user,
 reviewed_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(batch_id,source_id) REFERENCES client_intake.vehicle_row,
 CHECK((decision='LINK_EXISTING' AND model_id IS NOT NULL AND proposed_brand IS NULL AND proposed_model IS NULL)
 OR (decision='PROPOSE_NEW' AND model_id IS NULL AND nullif(btrim(proposed_brand),'') IS NOT NULL AND nullif(btrim(proposed_model),'') IS NOT NULL)
 OR (decision IN ('DEFER','REJECT') AND model_id IS NULL AND proposed_brand IS NULL AND proposed_model IS NULL))
);
CREATE FUNCTION client_intake.guard_identity_review() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,client_intake,catalogue AS $$
BEGIN
 IF TG_OP<>'INSERT' THEN RAISE EXCEPTION 'Review journal is append only' USING ERRCODE='23514'; END IF;
 IF NOT EXISTS(SELECT 1 FROM client_intake.identity_hint h WHERE h.batch_id=NEW.batch_id AND h.source_id=NEW.source_id AND h.token_order=NEW.token_order)
 THEN RAISE EXCEPTION 'Unknown or out-of-scope candidate' USING ERRCODE='23514'; END IF;
 NEW.reviewed_by=session_user; NEW.reviewed_at=now();
 RETURN NEW;
END $$;
CREATE TRIGGER identity_review_guard BEFORE INSERT OR UPDATE OR DELETE ON client_intake.identity_review FOR EACH ROW EXECUTE FUNCTION client_intake.guard_identity_review();
CREATE VIEW client_intake.review_worklist AS
SELECT h.*,r.brand,r.model_label,r.reconciliation_status,
 coalesce(d.decision,'PENDING') AS review_status,d.model_id AS reviewed_model_id,d.proposed_brand,d.proposed_model,
 d.reviewed_at,d.evidence_note
FROM client_intake.identity_hint h JOIN client_intake.reconciliation r USING(batch_id,source_id)
LEFT JOIN LATERAL (SELECT * FROM client_intake.identity_review d WHERE d.batch_id=h.batch_id AND d.source_id=h.source_id AND d.token_order=h.token_order ORDER BY d.id DESC LIMIT 1) d ON true;
CREATE VIEW catalogue.client_review_summary AS
SELECT s.*,
 (SELECT count(*) FROM client_intake.review_worklist w WHERE w.batch_id=s.batch_id) AS identity_candidates,
 (SELECT count(*) FROM client_intake.review_worklist w WHERE w.batch_id=s.batch_id AND w.existing_model_id IS NOT NULL) AS existing_identity_hints,
 (SELECT count(*) FROM client_intake.review_worklist w WHERE w.batch_id=s.batch_id AND w.review_status IN ('PENDING','DEFER')) AS pending_candidates,
 (SELECT count(*) FROM client_intake.review_worklist w WHERE w.batch_id=s.batch_id AND w.review_status NOT IN ('PENDING','DEFER')) AS reviewed_candidates,
 (SELECT count(*) FROM client_intake.identity_review d WHERE d.batch_id=s.batch_id) AS audit_events
FROM catalogue.client_import_summary s;
REVOKE ALL ON ALL TABLES IN SCHEMA client_intake FROM PUBLIC;
