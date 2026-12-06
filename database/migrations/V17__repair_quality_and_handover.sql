-- V17: finish authorized work, inspect quality, finalize charges and confirm handover.
-- Change orders remain fail-closed: this release cannot increase the approved amount.
ALTER TABLE service_ops.booking DROP CONSTRAINT booking_status_check;
ALTER TABLE service_ops.booking ADD CONSTRAINT booking_status_check CHECK(status IN
 ('REQUESTED','ASSIGNED','PICKED_UP','INSPECTING','ESTIMATE_PENDING','CANCELLED','AWAITING_APPROVAL','QUOTE_DECLINED','APPROVED','REPAIRING','QUALITY_PENDING','QUALITY_PASSED','READY_FOR_RETURN','RETURNED','COMPLETED'));
CREATE TABLE service_ops.repair_completion (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 booking_id bigint NOT NULL REFERENCES service_ops.booking,
 quotation_id bigint NOT NULL REFERENCES service_ops.quotation,
 technician_id bigint NOT NULL REFERENCES service_ops.technician,
 completion_note text NOT NULL CHECK(length(btrim(completion_note)) BETWEEN 5 AND 4000),
 recorded_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.quality_check (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 completion_id bigint NOT NULL UNIQUE REFERENCES service_ops.repair_completion,
 inspector_id bigint NOT NULL REFERENCES service_ops.technician,
 result text NOT NULL CHECK(result IN ('PASS','FAIL')),
 findings text NOT NULL CHECK(length(btrim(findings)) BETWEEN 5 AND 4000),
 checked_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.final_invoice (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 booking_id bigint NOT NULL UNIQUE REFERENCES service_ops.booking,
 quotation_id bigint NOT NULL UNIQUE REFERENCES service_ops.quotation,
 currency char(3) NOT NULL DEFAULT 'INR' CHECK(currency='INR'),
 approved_amount_paise bigint NOT NULL CHECK(approved_amount_paise>=0),
 final_amount_paise bigint NOT NULL CHECK(final_amount_paise BETWEEN 0 AND approved_amount_paise),
 issued_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.handover (
 booking_id bigint PRIMARY KEY REFERENCES service_ops.booking,
 technician_id bigint NOT NULL REFERENCES service_ops.technician,
 odometer_km integer CHECK(odometer_km BETWEEN 0 AND 2000000),
 return_note text NOT NULL CHECK(length(btrim(return_note)) BETWEEN 5 AND 2000),
 returned_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.handover_ack (
 booking_id bigint PRIMARY KEY REFERENCES service_ops.handover,
 customer_id bigint NOT NULL REFERENCES service_ops.customer,
 acknowledged_at timestamptz NOT NULL DEFAULT now()
);
CREATE TRIGGER repair_completion_immutable BEFORE UPDATE OR DELETE ON service_ops.repair_completion FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER quality_check_immutable BEFORE UPDATE OR DELETE ON service_ops.quality_check FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER final_invoice_immutable BEFORE UPDATE OR DELETE ON service_ops.final_invoice FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER handover_immutable BEFORE UPDATE OR DELETE ON service_ops.handover FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER handover_ack_immutable BEFORE UPDATE OR DELETE ON service_ops.handover_ack FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE FUNCTION service_ops.complete_repair(p_booking bigint,p_expected integer,p_subject text,p_note text)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; qid bigint; rid bigint;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 IF b.status<>'REPAIRING' THEN RAISE EXCEPTION 'Repair not in progress' USING ERRCODE='23514'; END IF;
 SELECT q.id INTO qid FROM service_ops.quotation q WHERE q.booking_id=b.id ORDER BY q.revision DESC LIMIT 1;
 IF qid IS NULL OR NOT EXISTS(SELECT 1 FROM service_ops.quotation_decision d WHERE d.quotation_id=qid AND d.customer_id=b.customer_id AND d.decision='APPROVED') THEN RAISE EXCEPTION 'Approved quotation required' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.repair_completion(booking_id,quotation_id,technician_id,completion_note) VALUES(b.id,qid,b.technician_id,p_note) RETURNING id INTO rid;
 UPDATE service_ops.booking SET status='QUALITY_PENDING',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,'QUALITY_PENDING',p_subject,'TECHNICIAN','Repair completion recorded',b.version+1);
 RETURN rid;
END $$;
CREATE FUNCTION service_ops.check_quality(p_booking bigint,p_expected integer,p_subject text,p_completion bigint,p_result text,p_findings text)
RETURNS integer LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; tid bigint; latest bigint; next_state text;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 SELECT id INTO tid FROM service_ops.technician WHERE auth_subject=p_subject AND active;
 IF tid IS NULL OR tid=b.technician_id THEN RAISE EXCEPTION 'Independent active inspector required' USING ERRCODE='42501'; END IF;
 SELECT id INTO latest FROM service_ops.repair_completion WHERE booking_id=b.id ORDER BY id DESC LIMIT 1;
 IF b.status<>'QUALITY_PENDING' OR latest IS NULL OR latest IS DISTINCT FROM p_completion OR p_result IS NULL OR p_result NOT IN ('PASS','FAIL') THEN RAISE EXCEPTION 'Quality check not permitted' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.quality_check(completion_id,inspector_id,result,findings) VALUES(latest,tid,p_result,p_findings);
 next_state=CASE WHEN p_result='PASS' THEN 'QUALITY_PASSED' ELSE 'REPAIRING' END;
 UPDATE service_ops.booking SET status=next_state,version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,next_state,p_subject,'TECHNICIAN','Independent quality result: '||p_result,b.version+1);
 RETURN b.version+1;
END $$;
CREATE FUNCTION service_ops.issue_final_invoice(p_booking bigint,p_expected integer,p_subject text,p_final bigint)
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
 IF cap IS NULL OR p_final IS NULL OR p_final<0 OR p_final>cap THEN RAISE EXCEPTION 'Invoice exceeds approved authorization' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.final_invoice(booking_id,quotation_id,approved_amount_paise,final_amount_paise) VALUES(b.id,qid,cap,p_final) RETURNING id INTO iid;
 UPDATE service_ops.booking SET status='READY_FOR_RETURN',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,'READY_FOR_RETURN',p_subject,'TECHNICIAN','Final charge record issued',b.version+1);
 RETURN iid;
END $$;
CREATE FUNCTION service_ops.record_return(p_booking bigint,p_expected integer,p_subject text,p_odometer integer,p_note text)
RETURNS integer LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 IF b.status<>'READY_FOR_RETURN' OR NOT EXISTS(SELECT 1 FROM service_ops.final_invoice WHERE booking_id=b.id) THEN RAISE EXCEPTION 'Return not permitted' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.handover(booking_id,technician_id,odometer_km,return_note) VALUES(b.id,b.technician_id,p_odometer,p_note);
 UPDATE service_ops.booking SET status='RETURNED',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,'RETURNED',p_subject,'TECHNICIAN','Vehicle returned, awaiting owner confirmation',b.version+1);
 RETURN b.version+1;
END $$;
CREATE FUNCTION service_ops.acknowledge_return(p_booking bigint,p_expected integer,p_subject text)
RETURNS integer LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.customer WHERE id=b.customer_id AND auth_subject=p_subject) THEN RAISE EXCEPTION 'Not booking owner' USING ERRCODE='42501'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF b.status<>'RETURNED' OR NOT EXISTS(SELECT 1 FROM service_ops.handover WHERE booking_id=b.id) THEN RAISE EXCEPTION 'Return acknowledgement not permitted' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.handover_ack(booking_id,customer_id) VALUES(b.id,b.customer_id);
 UPDATE service_ops.booking SET status='COMPLETED',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,'COMPLETED',p_subject,'CUSTOMER','Owner confirmed vehicle return',b.version+1);
 RETURN b.version+1;
END $$;
REVOKE ALL ON ALL TABLES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA service_ops FROM PUBLIC;
