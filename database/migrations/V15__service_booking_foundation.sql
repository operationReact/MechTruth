-- Operational domain separate from reference catalogue and private client intake.
-- No live customer records, payment rules or production credentials are seeded.
CREATE SCHEMA service_ops;
REVOKE ALL ON SCHEMA service_ops FROM PUBLIC;
CREATE TABLE service_ops.customer (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 auth_subject text NOT NULL UNIQUE CHECK(length(btrim(auth_subject)) BETWEEN 1 AND 200),
 display_name text NOT NULL CHECK(length(btrim(display_name)) BETWEEN 1 AND 120),
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE service_ops.technician (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 auth_subject text NOT NULL UNIQUE CHECK(length(btrim(auth_subject)) BETWEEN 1 AND 200),
 display_name text NOT NULL CHECK(length(btrim(display_name)) BETWEEN 1 AND 120),
 active boolean NOT NULL DEFAULT true
);
CREATE TABLE service_ops.vehicle (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 customer_id bigint NOT NULL REFERENCES service_ops.customer,
 model_id bigint REFERENCES catalogue.vehicle_model,
 reported_vehicle text NOT NULL CHECK(length(btrim(reported_vehicle)) BETWEEN 1 AND 200),
 reported_year smallint CHECK(reported_year BETWEEN 1900 AND 2100),
 created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(id,customer_id)
);
CREATE TABLE service_ops.booking (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 customer_id bigint NOT NULL REFERENCES service_ops.customer,
 vehicle_id bigint NOT NULL,
 technician_id bigint REFERENCES service_ops.technician,
 request_key uuid NOT NULL,
 service_type text NOT NULL CHECK(service_type IN ('CONSULTATION','SPARES','SERVICING')),
 issue_description text NOT NULL CHECK(length(btrim(issue_description)) BETWEEN 5 AND 2000),
 requested_slot timestamptz,
 status text NOT NULL DEFAULT 'REQUESTED' CHECK(status IN ('REQUESTED','ASSIGNED','PICKED_UP','INSPECTING','ESTIMATE_PENDING','CANCELLED')),
 version integer NOT NULL DEFAULT 0 CHECK(version>=0),
 created_at timestamptz NOT NULL DEFAULT now(),
 updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(vehicle_id,customer_id) REFERENCES service_ops.vehicle(id,customer_id),
 UNIQUE(customer_id,request_key)
);
CREATE INDEX booking_customer_idx ON service_ops.booking(customer_id,created_at DESC);
CREATE INDEX booking_technician_idx ON service_ops.booking(technician_id,status);
CREATE TABLE service_ops.booking_event (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 booking_id bigint NOT NULL REFERENCES service_ops.booking,
 previous_status text,
 next_status text NOT NULL,
 actor_subject text NOT NULL,
 actor_role text NOT NULL CHECK(actor_role IN ('CUSTOMER','DISPATCHER','TECHNICIAN')),
 note text NOT NULL CHECK(length(btrim(note)) BETWEEN 1 AND 1000),
 occurred_at timestamptz NOT NULL DEFAULT now(),
 booking_version integer NOT NULL,
 UNIQUE(booking_id,booking_version)
);
CREATE FUNCTION service_ops.guard_booking_event() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'Booking event history is append-only' USING ERRCODE='23514'; END $$;
CREATE TRIGGER booking_event_immutable BEFORE UPDATE OR DELETE ON service_ops.booking_event FOR EACH ROW EXECUTE FUNCTION service_ops.guard_booking_event();
-- Caller must be a trusted backend that binds subjects to authenticated principals.
-- These procedures are not granted to catalogue readers or publicly exposed.
CREATE FUNCTION service_ops.request_booking(p_subject text,p_vehicle bigint,p_request uuid,p_type text,p_issue text,p_slot timestamptz)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE cid bigint; bid bigint; existing service_ops.booking%ROWTYPE;
BEGIN
 SELECT id INTO cid FROM service_ops.customer WHERE auth_subject=p_subject;
 IF cid IS NULL OR NOT EXISTS(SELECT 1 FROM service_ops.vehicle WHERE id=p_vehicle AND customer_id=cid) THEN RAISE EXCEPTION 'Vehicle not available to customer' USING ERRCODE='42501'; END IF;
 INSERT INTO service_ops.booking(customer_id,vehicle_id,request_key,service_type,issue_description,requested_slot)
 VALUES(cid,p_vehicle,p_request,p_type,p_issue,p_slot) ON CONFLICT(customer_id,request_key) DO NOTHING RETURNING id INTO bid;
 IF bid IS NOT NULL THEN
  INSERT INTO service_ops.booking_event(booking_id,next_status,actor_subject,actor_role,note,booking_version) VALUES(bid,'REQUESTED',p_subject,'CUSTOMER','Booking requested',0);
  RETURN bid;
 END IF;
 SELECT * INTO existing FROM service_ops.booking WHERE customer_id=cid AND request_key=p_request;
 IF existing.vehicle_id IS DISTINCT FROM p_vehicle OR existing.service_type IS DISTINCT FROM p_type OR existing.issue_description IS DISTINCT FROM p_issue OR existing.requested_slot IS DISTINCT FROM p_slot THEN
  RAISE EXCEPTION 'Request key reused with different content' USING ERRCODE='23514';
 END IF;
 RETURN existing.id;
END $$;
-- Explicit allow-list; later estimate/repair states require separate approval workflows.
CREATE FUNCTION service_ops.advance_booking(p_id bigint,p_expected integer,p_subject text,p_role text,p_next text,p_technician bigint,p_note text)
RETURNS integer LANGUAGE plpgsql SET search_path=pg_catalog,service_ops AS $$
DECLARE b service_ops.booking%ROWTYPE; next_tech bigint;
BEGIN
 SELECT * INTO b FROM service_ops.booking WHERE id=p_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Booking version conflict' USING ERRCODE='40001'; END IF;
 next_tech=b.technician_id;
 IF p_role='DISPATCHER' AND b.status='REQUESTED' AND p_next='ASSIGNED' THEN
  IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=p_technician AND active) THEN RAISE EXCEPTION 'Active technician required' USING ERRCODE='23514'; END IF;
  next_tech=p_technician;
 ELSIF p_role='CUSTOMER' AND p_next='CANCELLED' AND b.status IN ('REQUESTED','ASSIGNED') THEN
  IF NOT EXISTS(SELECT 1 FROM service_ops.customer WHERE id=b.customer_id AND auth_subject=p_subject) THEN RAISE EXCEPTION 'Not booking owner' USING ERRCODE='42501'; END IF;
 ELSIF p_role='TECHNICIAN' AND ((b.status='ASSIGNED' AND p_next='PICKED_UP') OR (b.status='PICKED_UP' AND p_next='INSPECTING') OR (b.status='INSPECTING' AND p_next='ESTIMATE_PENDING')) THEN
  IF NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=b.technician_id AND auth_subject=p_subject AND active) THEN RAISE EXCEPTION 'Not assigned technician' USING ERRCODE='42501'; END IF;
 ELSE RAISE EXCEPTION 'Invalid booking transition' USING ERRCODE='23514';
 END IF;
 UPDATE service_ops.booking SET status=p_next,technician_id=next_tech,version=version+1,updated_at=now() WHERE id=p_id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version)
 VALUES(p_id,b.status,p_next,p_subject,p_role,p_note,b.version+1);
 RETURN b.version+1;
END $$;
REVOKE ALL ON ALL TABLES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_ops FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA service_ops FROM PUBLIC;
