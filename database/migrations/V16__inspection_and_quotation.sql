-- Inspection, immutable quotation revisions and explicit customer authorization.
ALTER TABLE service_ops.booking DROP CONSTRAINT booking_status_check;
ALTER TABLE service_ops.booking ADD CONSTRAINT booking_status_check CHECK(status IN
 ('REQUESTED','ASSIGNED','PICKED_UP','INSPECTING','ESTIMATE_PENDING','CANCELLED','AWAITING_APPROVAL','QUOTE_DECLINED','APPROVED','REPAIRING'));
CREATE TABLE service_ops.inspection_report (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 booking_id bigint NOT NULL REFERENCES service_ops.booking,
 technician_id bigint NOT NULL REFERENCES service_ops.technician,
 odometer_km integer CHECK(odometer_km BETWEEN 0 AND 2000000),
 findings text NOT NULL CHECK(length(btrim(findings)) BETWEEN 5 AND 4000),
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.quotation (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 booking_id bigint NOT NULL REFERENCES service_ops.booking,
 inspection_id bigint NOT NULL REFERENCES service_ops.inspection_report,
 revision integer NOT NULL CHECK(revision>0),
 technician_id bigint NOT NULL REFERENCES service_ops.technician,
 workshop_label text NOT NULL CHECK(length(btrim(workshop_label)) BETWEEN 1 AND 200),
 currency char(3) NOT NULL DEFAULT 'INR' CHECK(currency='INR'),
 expires_at timestamptz NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(booking_id,revision)
);
CREATE TABLE service_ops.quotation_line (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 quotation_id bigint NOT NULL REFERENCES service_ops.quotation,
 line_no integer NOT NULL CHECK(line_no BETWEEN 1 AND 100),
 component_id bigint REFERENCES catalogue.component_master,
 description text NOT NULL CHECK(length(btrim(description)) BETWEEN 1 AND 300),
 kind text NOT NULL CHECK(kind IN ('PART','LABOUR','OTHER')),
 workshop_amount_paise bigint NOT NULL CHECK(workshop_amount_paise BETWEEN 0 AND 10000000000),
 offered_amount_paise bigint NOT NULL CHECK(offered_amount_paise BETWEEN 0 AND workshop_amount_paise),
 UNIQUE(quotation_id,line_no)
);
CREATE TABLE service_ops.quotation_decision (
 quotation_id bigint PRIMARY KEY REFERENCES service_ops.quotation,
 customer_id bigint NOT NULL REFERENCES service_ops.customer,
 decision text NOT NULL CHECK(decision IN ('APPROVED','DECLINED')),
 acknowledged_amount_paise bigint NOT NULL CHECK(acknowledged_amount_paise>=0),
 decided_at timestamptz NOT NULL DEFAULT now()
);
CREATE VIEW service_ops.quotation_totals AS
 SELECT q.id,q.booking_id,q.revision,q.currency,q.expires_at,
 sum(l.workshop_amount_paise)::bigint AS workshop_total_paise,
 sum(l.offered_amount_paise)::bigint AS offered_total_paise,
 sum(l.workshop_amount_paise-l.offered_amount_paise)::bigint AS negotiated_savings_paise
 FROM service_ops.quotation q JOIN service_ops.quotation_line l ON l.quotation_id=q.id
 GROUP BY q.id;
CREATE TRIGGER inspection_immutable BEFORE UPDATE OR DELETE ON service_ops.inspection_report FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER quotation_immutable BEFORE UPDATE OR DELETE ON service_ops.quotation FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER quotation_line_immutable BEFORE UPDATE OR DELETE ON service_ops.quotation_line FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
CREATE TRIGGER quotation_decision_immutable BEFORE UPDATE OR DELETE ON service_ops.quotation_decision FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
-- Internal invoker-only functions. Backend must bind actor identity; no public execute grants.
CREATE FUNCTION service_ops.record_inspection(p_booking bigint,p_expected integer,p_subject text,p_odometer integer,p_findings text)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; rid bigint;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 IF b.status NOT IN ('INSPECTING','ESTIMATE_PENDING') THEN RAISE EXCEPTION 'Inspection not permitted' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.inspection_report(booking_id,technician_id,odometer_km,findings) VALUES(b.id,b.technician_id,p_odometer,p_findings) RETURNING id INTO rid;
 UPDATE service_ops.booking SET status='ESTIMATE_PENDING',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version)
 VALUES(b.id,b.status,'ESTIMATE_PENDING',p_subject,'TECHNICIAN','Inspection report recorded',b.version+1);
 RETURN rid;
END $$;
CREATE FUNCTION service_ops.submit_quotation(p_booking bigint,p_expected integer,p_subject text,p_inspection bigint,p_workshop text,p_expiry timestamptz,p_lines jsonb)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; qid bigint; rev integer; item jsonb; n integer:=0;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 IF b.status NOT IN ('ESTIMATE_PENDING','AWAITING_APPROVAL','QUOTE_DECLINED') THEN RAISE EXCEPTION 'Quotation not permitted' USING ERRCODE='23514'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.inspection_report WHERE id=p_inspection AND booking_id=b.id AND technician_id=b.technician_id) THEN RAISE EXCEPTION 'Booking inspection required' USING ERRCODE='23514'; END IF;
 IF p_expiry IS NULL OR p_expiry<=now() OR p_lines IS NULL OR jsonb_typeof(p_lines)<>'array' THEN RAISE EXCEPTION 'Invalid quotation' USING ERRCODE='23514'; END IF;
 IF jsonb_array_length(p_lines) NOT BETWEEN 1 AND 100 THEN RAISE EXCEPTION 'Invalid line count' USING ERRCODE='23514'; END IF;
 SELECT coalesce(max(revision),0)+1 INTO rev FROM service_ops.quotation WHERE booking_id=b.id;
 INSERT INTO service_ops.quotation(booking_id,inspection_id,revision,technician_id,workshop_label,expires_at)
 VALUES(b.id,p_inspection,rev,b.technician_id,p_workshop,p_expiry) RETURNING id INTO qid;
 FOR item IN SELECT value FROM jsonb_array_elements(p_lines) LOOP
  n=n+1;
  IF jsonb_typeof(item)<>'object' OR coalesce(item->>'workshop_amount_paise','') !~ '^[0-9]{1,11}$' OR coalesce(item->>'offered_amount_paise','') !~ '^[0-9]{1,11}$' THEN RAISE EXCEPTION 'Whole paise amounts required' USING ERRCODE='23514'; END IF;
  INSERT INTO service_ops.quotation_line(quotation_id,line_no,component_id,description,kind,workshop_amount_paise,offered_amount_paise)
  VALUES(qid,n,(item->>'component_id')::bigint,item->>'description',item->>'kind',(item->>'workshop_amount_paise')::bigint,(item->>'offered_amount_paise')::bigint);
 END LOOP;
 UPDATE service_ops.booking SET status='AWAITING_APPROVAL',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version)
 VALUES(b.id,b.status,'AWAITING_APPROVAL',p_subject,'TECHNICIAN','Quotation revision submitted',b.version+1);
 RETURN qid;
END $$;
CREATE FUNCTION service_ops.decide_quotation(p_booking bigint,p_expected integer,p_subject text,p_quote bigint,p_decision text,p_amount bigint)
RETURNS integer LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; q service_ops.quotation%ROWTYPE; total bigint; next_state text;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.customer WHERE id=b.customer_id AND auth_subject=p_subject) THEN RAISE EXCEPTION 'Not booking owner' USING ERRCODE='42501'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF b.status<>'AWAITING_APPROVAL' OR p_decision IS NULL OR p_decision NOT IN ('APPROVED','DECLINED') THEN RAISE EXCEPTION 'Decision not permitted' USING ERRCODE='23514'; END IF;
 SELECT * INTO q FROM service_ops.quotation WHERE booking_id=b.id ORDER BY revision DESC LIMIT 1;
 IF NOT FOUND OR q.id IS DISTINCT FROM p_quote OR q.expires_at<=now() THEN RAISE EXCEPTION 'Quote superseded or expired' USING ERRCODE='23514'; END IF;
 SELECT offered_total_paise INTO total FROM service_ops.quotation_totals WHERE id=q.id;
 IF total IS NULL OR total IS DISTINCT FROM p_amount THEN RAISE EXCEPTION 'Acknowledged total mismatch' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.quotation_decision(quotation_id,customer_id,decision,acknowledged_amount_paise) VALUES(q.id,b.customer_id,p_decision,total);
 next_state=CASE WHEN p_decision='APPROVED' THEN 'APPROVED' ELSE 'QUOTE_DECLINED' END;
 UPDATE service_ops.booking SET status=next_state,version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version)
 VALUES(b.id,b.status,next_state,p_subject,'CUSTOMER','Customer quotation decision',b.version+1);
 RETURN b.version+1;
END $$;
CREATE FUNCTION service_ops.start_repair(p_booking bigint,p_expected integer,p_subject text,p_quote bigint)
RETURNS integer LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; q service_ops.quotation%ROWTYPE;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 SELECT * INTO q FROM service_ops.quotation WHERE booking_id=b.id ORDER BY revision DESC LIMIT 1;
 IF b.status<>'APPROVED' OR NOT FOUND OR q.id IS DISTINCT FROM p_quote OR q.expires_at<=now() OR NOT EXISTS(
 SELECT 1 FROM service_ops.quotation_decision d JOIN service_ops.quotation_totals t ON t.id=d.quotation_id
 WHERE d.quotation_id=q.id AND d.customer_id=b.customer_id AND d.decision='APPROVED' AND d.acknowledged_amount_paise=t.offered_total_paise)
 THEN RAISE EXCEPTION 'Current customer-approved quotation required' USING ERRCODE='23514'; END IF;
 UPDATE service_ops.booking SET status='REPAIRING',version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version)
 VALUES(b.id,b.status,'REPAIRING',p_subject,'TECHNICIAN','Approved repair started',b.version+1);
 RETURN b.version+1;
END $$;
REVOKE ALL ON ALL TABLES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA service_ops FROM PUBLIC;
