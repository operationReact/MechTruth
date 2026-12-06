\set ON_ERROR_STOP on
BEGIN;
DO $$ DECLARE oid bigint; url text; base_supported bigint; base_pending bigint; base_unreachable bigint; BEGIN
 SELECT observation_id,source_url INTO oid,url FROM catalogue.market_evidence_worklist WHERE audit_status='NEEDS_REVIEW' ORDER BY observation_id LIMIT 1;
 SELECT supported,needs_review,unreachable INTO base_supported,base_pending,base_unreachable FROM catalogue.market_evidence_audit_summary;
 IF NOT EXISTS(SELECT 1 FROM catalogue.market_evidence_audit_summary WHERE total_observations>=191 AND needs_review>0) THEN RAISE EXCEPTION 'Unexpected initial audit counts'; END IF;
 BEGIN
 INSERT INTO catalogue.market_evidence_audit(observation_id,source_url_snapshot,decision,evidence_note) VALUES(oid,'https://example.invalid','SUPPORTED','Synthetic fixture only; never production evidence');
 RAISE EXCEPTION 'Wrong URL accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO catalogue.market_evidence_audit(observation_id,source_url_snapshot,decision,evidence_note) VALUES(oid,url,'SUPPORTED','Synthetic fixture only; never production evidence');
 IF NOT EXISTS(SELECT 1 FROM catalogue.market_evidence_audit_summary WHERE supported=base_supported+1 AND needs_review=base_pending-1) THEN RAISE EXCEPTION 'Audit not reflected'; END IF;
 BEGIN
 UPDATE catalogue.market_evidence_audit SET decision='UNSUPPORTED' WHERE observation_id=oid;
 RAISE EXCEPTION 'Mutable audit'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO catalogue.market_evidence_audit(observation_id,source_url_snapshot,decision,evidence_note) VALUES(oid,url,'UNREACHABLE','Synthetic follow-up audit; not a real URL check');
 IF NOT EXISTS(SELECT 1 FROM catalogue.market_evidence_audit_summary WHERE supported=base_supported AND unreachable=base_unreachable+1 AND needs_review=base_pending-1) THEN RAISE EXCEPTION 'Latest audit not reflected'; END IF;
 IF EXISTS(SELECT 1 FROM catalogue.vehicle_configuration WHERE status='VERIFIED') OR EXISTS(SELECT 1 FROM catalogue.verified_fitment_candidates) THEN RAISE EXCEPTION 'Unexpected verified data'; END IF;
END $$;
ROLLBACK;
