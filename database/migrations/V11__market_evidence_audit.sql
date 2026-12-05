-- Evidence audit is independent of model discovery and never verifies a configuration.
CREATE TABLE catalogue.market_evidence_audit (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 observation_id bigint NOT NULL REFERENCES catalogue.vehicle_market_observation,
 source_url_snapshot text NOT NULL CHECK(source_url_snapshot LIKE 'https://%'),
 decision text NOT NULL CHECK(decision IN ('SUPPORTED','PARTIAL','UNSUPPORTED','UNREACHABLE','NEEDS_REVIEW')),
 evidence_note text NOT NULL CHECK(length(btrim(evidence_note)) BETWEEN 20 AND 2000),
 checked_at timestamptz NOT NULL DEFAULT now(),
 checked_by name NOT NULL DEFAULT session_user
);
CREATE INDEX market_evidence_audit_latest_idx ON catalogue.market_evidence_audit(observation_id,id DESC);
CREATE FUNCTION catalogue.guard_market_evidence_audit() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,catalogue AS $$
BEGIN
 IF TG_OP <> 'INSERT' THEN RAISE EXCEPTION 'Evidence audit is append only' USING ERRCODE='23514'; END IF;
 IF NOT EXISTS(SELECT 1 FROM catalogue.vehicle_market_observation o WHERE o.id=NEW.observation_id AND o.source_url=NEW.source_url_snapshot) THEN
  RAISE EXCEPTION 'Evidence URL does not match observation' USING ERRCODE='23514';
 END IF;
 NEW.checked_at=now(); NEW.checked_by=session_user;
 RETURN NEW;
END $$;
CREATE TRIGGER market_evidence_audit_guard BEFORE INSERT OR UPDATE OR DELETE ON catalogue.market_evidence_audit FOR EACH ROW EXECUTE FUNCTION catalogue.guard_market_evidence_audit();
CREATE VIEW catalogue.market_evidence_worklist AS
SELECT o.id AS observation_id,m.name AS manufacturer,v.name AS model,o.observed_year,o.evidence_kind,o.source_url,
 CASE WHEN a.id IS NULL OR a.source_url_snapshot IS DISTINCT FROM o.source_url THEN 'NEEDS_REVIEW' ELSE a.decision END AS audit_status,
 a.checked_at
FROM catalogue.vehicle_market_observation o JOIN catalogue.vehicle_model v ON v.id=o.model_id JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id
LEFT JOIN LATERAL (SELECT * FROM catalogue.market_evidence_audit a WHERE a.observation_id=o.id ORDER BY a.id DESC LIMIT 1) a ON true;
CREATE VIEW catalogue.market_evidence_audit_summary AS
SELECT count(*) AS total_observations,count(*) FILTER(WHERE audit_status='SUPPORTED') AS supported,
 count(*) FILTER(WHERE audit_status='PARTIAL') AS partial,
 count(*) FILTER(WHERE audit_status='UNSUPPORTED') AS unsupported,
 count(*) FILTER(WHERE audit_status='UNREACHABLE') AS unreachable,
 count(*) FILTER(WHERE audit_status='NEEDS_REVIEW') AS needs_review
FROM catalogue.market_evidence_worklist;
REVOKE ALL ON catalogue.market_evidence_audit FROM PUBLIC;
