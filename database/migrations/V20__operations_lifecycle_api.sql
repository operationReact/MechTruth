-- V20: authenticated service lifecycle API boundary.
-- Explicit dispatcher authorization is required for independent quality checks.
CREATE TABLE service_ops.quality_assignment (
 booking_id bigint PRIMARY KEY REFERENCES service_ops.booking,
 inspector_id bigint NOT NULL REFERENCES service_ops.technician,
 assigned_by text NOT NULL REFERENCES service_ops.dispatcher(auth_subject),
 assigned_at timestamptz NOT NULL DEFAULT now()
);
CREATE FUNCTION service_api.assign_quality(p_subject text,p_booking bigint,p_expected integer,p_inspector bigint)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
DECLARE b service_ops.booking%ROWTYPE;
BEGIN
 PERFORM service_api.assert_actor(p_subject,'DISPATCHER');
 SELECT * INTO b FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown booking' USING ERRCODE='22023'; END IF;
 IF b.version<>p_expected THEN RAISE EXCEPTION 'Version conflict' USING ERRCODE='40001'; END IF;
 IF b.status<>'QUALITY_PENDING' OR p_inspector IS NULL OR p_inspector=b.technician_id OR NOT EXISTS(SELECT 1 FROM service_ops.technician WHERE id=p_inspector AND active) THEN RAISE EXCEPTION 'Independent inspector required' USING ERRCODE='23514'; END IF;
 INSERT INTO service_ops.quality_assignment(booking_id,inspector_id,assigned_by) VALUES(b.id,p_inspector,p_subject)
 ON CONFLICT(booking_id) DO UPDATE SET inspector_id=excluded.inspector_id,assigned_by=excluded.assigned_by,assigned_at=now();
 UPDATE service_ops.booking SET version=version+1,updated_at=now() WHERE id=b.id;
 INSERT INTO service_ops.booking_event(booking_id,previous_status,next_status,actor_subject,actor_role,note,booking_version) VALUES(b.id,b.status,b.status,p_subject,'DISPATCHER','Quality inspector assigned',b.version+1);
 RETURN b.version+1;
END $$;
CREATE FUNCTION service_api.check_quality(p_subject text,p_booking bigint,p_expected integer,p_completion bigint,p_result text,p_findings text)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
DECLARE result_version integer;
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 PERFORM 1 FROM service_ops.booking WHERE id=p_booking FOR UPDATE;
 IF NOT EXISTS(SELECT 1 FROM service_ops.quality_assignment a JOIN service_ops.technician t ON t.id=a.inspector_id WHERE a.booking_id=p_booking AND t.auth_subject=p_subject AND t.active) THEN RAISE EXCEPTION 'Not assigned quality inspector' USING ERRCODE='42501'; END IF;
 result_version=service_ops.check_quality(p_booking,p_expected,p_subject,p_completion,p_result,p_findings);
 DELETE FROM service_ops.quality_assignment WHERE booking_id=p_booking;
 RETURN result_version;
END $$;
CREATE FUNCTION service_api.record_inspection(p_subject text,p_booking bigint,p_expected integer,p_odometer integer,p_findings text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN service_ops.record_inspection(p_booking,p_expected,p_subject,p_odometer,p_findings);
END $$;
CREATE FUNCTION service_api.submit_quotation(p_subject text,p_booking bigint,p_expected integer,p_inspection bigint,p_workshop text,p_expiry timestamptz,p_lines jsonb)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN service_ops.submit_quotation(p_booking,p_expected,p_subject,p_inspection,p_workshop,p_expiry,p_lines);
END $$;
CREATE FUNCTION service_api.decide_quotation(p_subject text,p_booking bigint,p_expected integer,p_quote bigint,p_decision text,p_amount bigint)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'CUSTOMER');
 RETURN service_ops.decide_quotation(p_booking,p_expected,p_subject,p_quote,p_decision,p_amount);
END $$;
CREATE FUNCTION service_api.start_repair(p_subject text,p_booking bigint,p_expected integer,p_quote bigint)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN service_ops.start_repair(p_booking,p_expected,p_subject,p_quote);
END $$;
CREATE FUNCTION service_api.propose_change(p_subject text,p_booking bigint,p_expected integer,p_description text,p_amount bigint,p_expiry timestamptz)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN service_ops.propose_change(p_booking,p_expected,p_subject,p_description,p_amount,p_expiry);
END $$;
CREATE FUNCTION service_api.decide_change(p_subject text,p_booking bigint,p_expected integer,p_change bigint,p_decision text,p_amount bigint)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'CUSTOMER');
 RETURN service_ops.decide_change(p_booking,p_expected,p_subject,p_change,p_decision,p_amount);
END $$;
CREATE FUNCTION service_api.complete_repair(p_subject text,p_booking bigint,p_expected integer,p_note text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN service_ops.complete_repair(p_booking,p_expected,p_subject,p_note);
END $$;
CREATE FUNCTION service_api.issue_final_invoice(p_subject text,p_booking bigint,p_expected integer,p_final bigint)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN service_ops.issue_final_invoice(p_booking,p_expected,p_subject,p_final);
END $$;
CREATE FUNCTION service_api.record_return(p_subject text,p_booking bigint,p_expected integer,p_odometer integer,p_note text)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN service_ops.record_return(p_booking,p_expected,p_subject,p_odometer,p_note);
END $$;
CREATE FUNCTION service_api.acknowledge_return(p_subject text,p_booking bigint,p_expected integer)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'CUSTOMER');
 RETURN service_ops.acknowledge_return(p_booking,p_expected,p_subject);
END $$;
-- Scoped read model. Inspector can view the current assigned booking only.
CREATE FUNCTION service_api.booking_detail(p_subject text,p_role text,p_booking bigint)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
DECLARE b service_ops.booking%ROWTYPE; result jsonb;
BEGIN
 PERFORM service_api.assert_actor(p_subject,p_role);
 SELECT * INTO b FROM service_ops.booking x WHERE x.id=p_booking AND (
 (p_role='CUSTOMER' AND EXISTS(SELECT 1 FROM service_ops.customer c WHERE c.id=x.customer_id AND c.auth_subject=p_subject))
 OR (p_role='TECHNICIAN' AND EXISTS(SELECT 1 FROM service_ops.technician t WHERE t.active AND t.auth_subject=p_subject AND (t.id=x.technician_id OR EXISTS(SELECT 1 FROM service_ops.quality_assignment a WHERE a.booking_id=x.id AND a.inspector_id=t.id))))
 OR p_role='DISPATCHER');
 IF NOT FOUND THEN RAISE EXCEPTION 'Booking unavailable' USING ERRCODE='42501'; END IF;
 SELECT jsonb_build_object('id',b.id,'status',b.status,'version',b.version,'vehicle_id',b.vehicle_id,'service_type',b.service_type,
 'inspections',coalesce((SELECT jsonb_agg(jsonb_build_object('id',i.id,'odometer_km',i.odometer_km,'findings',i.findings) ORDER BY i.id) FROM service_ops.inspection_report i WHERE i.booking_id=b.id),'[]'::jsonb),
 'quotations',coalesce((SELECT jsonb_agg(jsonb_build_object('id',q.id,'revision',q.revision,'workshop_label',q.workshop_label,'expires_at',q.expires_at,'offered_total_paise',t.offered_total_paise,'workshop_total_paise',t.workshop_total_paise,'negotiated_savings_paise',t.negotiated_savings_paise,'decision',d.decision,'lines',(SELECT jsonb_agg(jsonb_build_object('description',l.description,'kind',l.kind,'workshop_amount_paise',l.workshop_amount_paise,'offered_amount_paise',l.offered_amount_paise) ORDER BY l.line_no) FROM service_ops.quotation_line l WHERE l.quotation_id=q.id)) ORDER BY q.revision) FROM service_ops.quotation q JOIN service_ops.quotation_totals t ON t.id=q.id LEFT JOIN service_ops.quotation_decision d ON d.quotation_id=q.id WHERE q.booking_id=b.id),'[]'::jsonb),
 'changes',coalesce((SELECT jsonb_agg(jsonb_build_object('id',c.id,'description',c.description,'additional_amount_paise',c.additional_amount_paise,'expires_at',c.expires_at,'decision',d.decision) ORDER BY c.id) FROM service_ops.change_order c LEFT JOIN service_ops.change_decision d ON d.change_order_id=c.id WHERE c.booking_id=b.id),'[]'::jsonb),
 'completions',coalesce((SELECT jsonb_agg(jsonb_build_object('id',r.id,'completion_note',r.completion_note,'quality_result',q.result,'quality_findings',q.findings) ORDER BY r.id) FROM service_ops.repair_completion r LEFT JOIN service_ops.quality_check q ON q.completion_id=r.id WHERE r.booking_id=b.id),'[]'::jsonb),
 'final_charge',(SELECT jsonb_build_object('approved_amount_paise',f.approved_amount_paise,'final_amount_paise',f.final_amount_paise) FROM service_ops.final_invoice f WHERE f.booking_id=b.id),
 'returned_at',(SELECT h.returned_at FROM service_ops.handover h WHERE h.booking_id=b.id)) INTO result;
 RETURN result::text;
END $$;
CREATE FUNCTION service_api.quality_queue(p_subject text)
RETURNS TABLE(booking_id bigint,version integer,completion_id bigint)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,service_ops,pg_temp AS $$
BEGIN
 PERFORM service_api.assert_actor(p_subject,'TECHNICIAN');
 RETURN QUERY SELECT b.id,b.version,(SELECT r.id FROM service_ops.repair_completion r WHERE r.booking_id=b.id ORDER BY r.id DESC LIMIT 1)
 FROM service_ops.booking b JOIN service_ops.quality_assignment a ON a.booking_id=b.id JOIN service_ops.technician t ON t.id=a.inspector_id WHERE t.auth_subject=p_subject AND t.active AND b.status='QUALITY_PENDING' ORDER BY b.id LIMIT 100;
END $$;
REVOKE ALL ON service_ops.quality_assignment FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA service_api FROM PUBLIC;
