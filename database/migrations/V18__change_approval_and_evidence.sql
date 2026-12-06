-- Private additive change authorization; base quote stays immutable.
ALTER TABLE service_ops.booking DROP CONSTRAINT booking_status_check;
ALTER TABLE service_ops.booking ADD CONSTRAINT booking_status_check CHECK(status IN
 ('REQUESTED','ASSIGNED','PICKED_UP','INSPECTING','ESTIMATE_PENDING','CANCELLED','AWAITING_APPROVAL','QUOTE_DECLINED','APPROVED','REPAIRING','CHANGE_PENDING','QUALITY_PENDING','QUALITY_PASSED','READY_FOR_RETURN','RETURNED','COMPLETED'));
CREATE TABLE service_ops.change_order (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 booking_id bigint NOT NULL REFERENCES service_ops.booking,
 base_quotation_id bigint NOT NULL REFERENCES service_ops.quotation,
 technician_id bigint NOT NULL REFERENCES service_ops.technician,
 description text NOT NULL CHECK(length(btrim(description)) BETWEEN 5 AND 4000),
 additional_amount_paise bigint NOT NULL CHECK(additional_amount_paise BETWEEN 0 AND 10000000000),
 expires_at timestamptz NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.change_decision (
 change_order_id bigint PRIMARY KEY REFERENCES service_ops.change_order,
 customer_id bigint NOT NULL REFERENCES service_ops.customer,
 decision text NOT NULL CHECK(decision IN ('APPROVED','DECLINED')),
 acknowledged_amount_paise bigint NOT NULL CHECK(acknowledged_amount_paise>=0),
 decided_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.evidence_record (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 booking_id bigint NOT NULL REFERENCES service_ops.booking,
 technician_id bigint NOT NULL REFERENCES service_ops.technician,
 phase text NOT NULL CHECK(phase IN ('PICKUP','INSPECTION','BEFORE_REPAIR','AFTER_REPAIR','RETURN')),
 object_key text NOT NULL UNIQUE CHECK(length(object_key)<=300),
 sha256 text NOT NULL CHECK(sha256 ~ '^[a-f0-9]{64}$'),
 content_type text NOT NULL CHECK(content_type IN ('image/jpeg','image/png','image/webp')),
 byte_count integer NOT NULL CHECK(byte_count BETWEEN 1 AND 10485760),
 note text NOT NULL CHECK(length(btrim(note)) BETWEEN 1 AND 1000),
 storage_status text NOT NULL DEFAULT 'UNVERIFIED' CHECK(storage_status='UNVERIFIED'),
 recorded_at timestamptz NOT NULL DEFAULT now(),
 CHECK(object_key ~ ('^service-evidence/'||booking_id::text||'/[a-f0-9-]{36}/[a-f0-9]{64}$')),
 CHECK(right(object_key,64)=sha256)
);
CREATE TRIGGER change_order_immutable BEFORE UPDATE OR DELETE ON service_ops.change_order FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER change_decision_immutable BEFORE UPDATE OR DELETE ON service_ops.change_decision FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER evidence_record_immutable BEFORE UPDATE OR DELETE ON service_ops.evidence_record FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE FUNCTION service_ops.propose_change(p_booking bigint,p_expected integer,p_subject text,p_description text,p_amount bigint,p_expiry timestamptz)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; qid bigint; cid bigint;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 IF b.status<>'REPAIRING' OR p_expiry IS NULL OR p_expiry<=now() THEN RAISE EXCEPTION 'Change not permitted' USING ERRCODE='23514'; END IF;
 SELECT q.id INTO qid FROM service_ops.quotation q JOIN service_ops.quotation_decision d ON d.quotation_id=q.id WHERE q.booking_id=b.id AND d.customer_id=b.customer_id AND d.decision='APPROVED' ORDER BY q.revision DESC LIMIT 1;
 IF qid IS NULL THEN RAISE EXCEPTION 'Base authorization required' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.change_order(booking_id,base_quotation_id,technician_id,description,additional_amount_paise,expires_at) VALUES(b.id,qid,b.technician_id,p_description,p_amount,p_expiry) RETURNING id INTO cid;
 UPDATE service_ops.booking SET status='CHANGE_PENDING',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,'CHANGE_PENDING',p_subject,'TECHNICIAN','Additional work proposed; repair paused',b.version+1);
 RETURN cid;
END $$;
CREATE FUNCTION service_ops.decide_change(p_booking bigint,p_expected integer,p_subject text,p_change bigint,p_decision text,p_amount bigint)
RETURNS integer LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; c service_ops.change_order%ROWTYPE;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.customer WHERE id=b.customer_id AND auth_subject=p_subject) THEN RAISE EXCEPTION 'Not booking owner' USING ERRCODE='42501'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 SELECT * INTO c FROM service_ops.change_order WHERE booking_id=b.id ORDER BY id DESC LIMIT 1;
 IF b.status<>'CHANGE_PENDING' OR NOT FOUND OR c.id IS DISTINCT FROM p_change OR p_decision IS NULL OR p_decision NOT IN ('APPROVED','DECLINED') OR (p_decision='APPROVED' AND c.expires_at<=now()) OR p_amount IS DISTINCT FROM c.additional_amount_paise THEN
 RAISE EXCEPTION 'Current change and exact amount required' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.change_decision(change_order_id,customer_id,decision,acknowledged_amount_paise) VALUES(c.id,b.customer_id,p_decision,p_amount);
 UPDATE service_ops.booking SET status='REPAIRING',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,'REPAIRING',p_subject,'CUSTOMER','Additional work decision: '||p_decision,b.version+1);
 RETURN b.version+1;
END $$;
-- Metadata only. An uploader must independently verify bytes, scope and authorization.
CREATE FUNCTION service_ops.register_evidence(p_booking bigint,p_expected integer,p_subject text,p_phase text,p_key text,p_hash text,p_type text,p_size integer,p_note text)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; eid bigint;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 IF NOT coalesce((p_phase='PICKUP' AND b.status IN ('ASSIGNED','PICKED_UP')) OR (p_phase='INSPECTION' AND b.status IN ('INSPECTING','ESTIMATE_PENDING')) OR (p_phase='BEFORE_REPAIR' AND b.status IN ('APPROVED','REPAIRING')) OR (p_phase='AFTER_REPAIR' AND b.status IN ('REPAIRING','QUALITY_PENDING','QUALITY_PASSED')) OR (p_phase='RETURN' AND b.status IN ('READY_FOR_RETURN','RETURNED')),false) THEN RAISE EXCEPTION 'Evidence phase not permitted' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.evidence_record(booking_id,technician_id,phase,object_key,sha256,content_type,byte_count,note) VALUES(b.id,b.technician_id,p_phase,p_key,p_hash,p_type,p_size,p_note) RETURNING id INTO eid;
 RETURN eid;
END $$;
CREATE OR REPLACE FUNCTION service_ops.issue_final_invoice(p_booking bigint,p_expected integer,p_subject text,p_final bigint)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; qid bigint; rid bigint; cap bigint; iid bigint;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 SELECT id,quotation_id INTO rid,qid FROM service_ops.repair_completion WHERE booking_id=b.id ORDER BY id DESC LIMIT 1;
 IF b.status<>'QUALITY_PASSED' OR NOT EXISTS(SELECT 1 FROM service_ops.quality_check WHERE completion_id=rid AND result='PASS') THEN RAISE EXCEPTION 'Passing quality check required' USING ERRCODE='23514'; END IF;
 SELECT d.acknowledged_amount_paise INTO cap FROM service_ops.quotation_decision d JOIN service_ops.quotation_totals t ON t.id=d.quotation_id WHERE d.quotation_id=qid AND d.customer_id=b.customer_id AND d.decision='APPROVED' AND d.acknowledged_amount_paise=t.offered_total_paise;
 IF cap IS NOT NULL THEN
  SELECT cap+coalesce(sum(d.acknowledged_amount_paise),0)::bigint INTO cap
  FROM service_ops.change_order c JOIN service_ops.change_decision d ON d.change_order_id=c.id
  WHERE c.booking_id=b.id AND c.base_quotation_id=qid AND d.customer_id=b.customer_id AND d.decision='APPROVED' AND d.acknowledged_amount_paise=c.additional_amount_paise;
 END IF;
 IF cap IS NULL OR p_final IS NULL OR p_final<0 OR p_final>cap THEN RAISE EXCEPTION 'Invoice exceeds approved authorization' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.final_invoice(booking_id,quotation_id,approved_amount_paise,final_amount_paise) VALUES(b.id,qid,cap,p_final) RETURNING id INTO iid;
 UPDATE service_ops.booking SET status='READY_FOR_RETURN',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,'READY_FOR_RETURN',p_subject,'TECHNICIAN','Final charge record issued',b.version+1);
 RETURN iid;
END $$;

REVOKE ALL ON ALL TABLES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA service_ops FROM PUBLIC;
