-- Narrow service boundary; only a trusted authenticated application may execute wrappers.
CREATE SCHEMA service_api;
REVOKE ALL ON SCHEMA service_api FROM PUBLIC;
CREATE TABLE service_ops.dispatcher (
 auth_subject text PRIMARY KEY CHECK(length(btrim(auth_subject)) BETWEEN 1 AND 200),
 active boolean NOT NULL DEFAULT true
);
CREATE FUNCTION service_api.assert_actor(p_subject text,p_role text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 IF NOT coalesce((p_role='CUSTOMER' AND EXISTS(SELECT 1 FROM service_ops.customer WHERE auth_subject=p_subject)) OR
 (p_role='TECHNICIAN' AND EXISTS(SELECT 1 FROM service_ops.technician WHERE auth_subject=p_subject AND active)) OR
 (p_role='DISPATCHER' AND EXISTS(SELECT 1 FROM service_ops.dispatcher WHERE auth_subject=p_subject AND active)),false)
 THEN RAISE EXCEPTION 'Actor not provisioned' USING ERRCODE='42501'; END IF;
END $$;
CREATE FUNCTION service_api.list_vehicles(p_subject text)
RETURNS TABLE(id bigint,model_id bigint,reported_vehicle text,reported_year smallint)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'CUSTOMER');
 RETURN QUERY SELECT v.id,v.model_id,v.reported_vehicle,v.reported_year FROM service_ops.vehicle v
 JOIN service_ops.customer c ON c.id=v.customer_id WHERE c.auth_subject=p_subject ORDER BY v.id DESC LIMIT 100;
END $$;
CREATE FUNCTION service_api.add_vehicle(p_subject text,p_model bigint,p_label text,p_year smallint)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
DECLARE cid bigint;vid bigint;
BEGIN
 PERFORM service_api.assert_actor(p_subject,'CUSTOMER');
 SELECT id INTO cid FROM service_ops.customer WHERE auth_subject=p_subject;
 INSERT INTO service_ops.vehicle(customer_id,model_id,reported_vehicle,reported_year) VALUES(cid,p_model,p_label,p_year) RETURNING id INTO vid;
 RETURN vid;
END $$;
CREATE FUNCTION service_api.request_booking(p_subject text,p_vehicle bigint,p_request uuid,p_type text,p_issue text,p_slot timestamptz)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'CUSTOMER');
 RETURN service_ops.request_booking(p_subject,p_vehicle,p_request,p_type,p_issue,p_slot);
END $$;
CREATE FUNCTION service_api.list_bookings(p_subject text,p_role text,p_limit integer,p_offset integer)
RETURNS TABLE(id bigint,vehicle_id bigint,reported_vehicle text,service_type text,issue_description text,requested_slot timestamptz,status text,version integer,technician_id bigint,created_at timestamptz)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,p_role);
 IF p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 OR p_offset IS NULL OR p_offset NOT BETWEEN 0 AND 10000 THEN RAISE EXCEPTION 'Invalid page' USING ERRCODE='22023'; END IF;
 RETURN QUERY SELECT b.id,b.vehicle_id,v.reported_vehicle,b.service_type,b.issue_description,b.requested_slot,b.status,b.version,b.technician_id,b.created_at
 FROM service_ops.booking b JOIN service_ops.vehicle v ON v.id=b.vehicle_id JOIN service_ops.customer c ON c.id=b.customer_id
 LEFT JOIN service_ops.technician t ON t.id=b.technician_id
 WHERE (p_role='CUSTOMER' AND c.auth_subject=p_subject) OR (p_role='TECHNICIAN' AND t.auth_subject=p_subject AND t.active) OR p_role='DISPATCHER'
 ORDER BY b.id DESC LIMIT p_limit OFFSET p_offset;
END $$;
CREATE FUNCTION service_api.list_technicians(p_subject text)
RETURNS TABLE(id bigint,display_name text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'DISPATCHER');
 RETURN QUERY SELECT t.id,t.display_name FROM service_ops.technician t WHERE t.active ORDER BY t.display_name,t.id LIMIT 100;
END $$;
CREATE FUNCTION service_api.booking_events(p_subject text,p_role text,p_booking bigint)
RETURNS TABLE(previous_status text,next_status text,actor_role text,occurred_at timestamptz,booking_version integer)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,p_role);
 IF NOT EXISTS(SELECT 1 FROM service_ops.booking b JOIN service_ops.customer c ON c.id=b.customer_id LEFT JOIN service_ops.technician t ON t.id=b.technician_id
 WHERE b.id=p_booking AND ((p_role='CUSTOMER' AND c.auth_subject=p_subject) OR (p_role='TECHNICIAN' AND t.auth_subject=p_subject AND t.active) OR p_role='DISPATCHER')) THEN RAISE EXCEPTION 'Booking unavailable' USING ERRCODE='42501'; END IF;
 RETURN QUERY SELECT e.previous_status,e.next_status,e.actor_role,e.occurred_at,e.booking_version FROM service_ops.booking_event e WHERE e.booking_id=p_booking ORDER BY e.booking_version;
END $$;
CREATE FUNCTION service_api.advance_booking(p_subject text,p_role text,p_booking bigint,p_expected integer,p_next text,p_technician bigint,p_note text)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,p_role);
 IF NOT coalesce((p_role='DISPATCHER' AND p_next='ASSIGNED') OR (p_role='CUSTOMER' AND p_next='CANCELLED') OR (p_role='TECHNICIAN' AND p_next IN ('PICKED_UP','INSPECTING')),false) THEN RAISE EXCEPTION 'Transition unavailable through this endpoint' USING ERRCODE='42501'; END IF;
 RETURN service_ops.advance_booking(p_booking,p_expected,p_subject,p_role,p_next,p_technician,p_note);
END $$;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA service_api FROM PUBLIC;
REVOKE ALL ON service_ops.dispatcher FROM PUBLIC;
