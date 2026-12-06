\set ON_ERROR_STOP on
BEGIN;
DO $$ DECLARE c1 bigint;c2 bigint;t1 bigint;t2 bigint;v1 bigint;v2 bigint;b bigint;r bigint;k uuid:='10000000-0000-4000-8000-000000000001'; BEGIN
 INSERT INTO service_ops.customer(auth_subject,display_name) VALUES('fixture/customer-1','Synthetic customer 1') RETURNING id INTO c1;
 INSERT INTO service_ops.customer(auth_subject,display_name) VALUES('fixture/customer-2','Synthetic customer 2') RETURNING id INTO c2;
 INSERT INTO service_ops.technician(auth_subject,display_name) VALUES('fixture/tech-1','Synthetic technician 1') RETURNING id INTO t1;
 INSERT INTO service_ops.technician(auth_subject,display_name) VALUES('fixture/tech-2','Synthetic technician 2') RETURNING id INTO t2;
 INSERT INTO service_ops.vehicle(customer_id,reported_vehicle,reported_year) VALUES(c1,'Synthetic car',2020) RETURNING id INTO v1;
 INSERT INTO service_ops.vehicle(customer_id,reported_vehicle) VALUES(c2,'Other synthetic car') RETURNING id INTO v2;
 b=service_ops.request_booking('fixture/customer-1',v1,k,'SERVICING','Routine service requested',NULL);
 r=service_ops.request_booking('fixture/customer-1',v1,k,'SERVICING','Routine service requested',NULL);
 IF b<>r OR (SELECT count(*) FROM service_ops.booking_event WHERE booking_id=b)<>1 THEN RAISE EXCEPTION 'Duplicate request'; END IF;
 BEGIN PERFORM service_ops.request_booking('fixture/customer-1',v2,k,'SERVICING','Routine service requested',NULL); RAISE EXCEPTION 'Cross customer allowed'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN PERFORM service_ops.request_booking('fixture/customer-1',v1,k,'SPARES','Changed request',NULL); RAISE EXCEPTION 'Changed replay accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN PERFORM service_ops.advance_booking(b,0,'fixture/customer-2','CUSTOMER','CANCELLED',NULL,'Attempt cancellation'); RAISE EXCEPTION 'Other owner allowed'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN PERFORM service_ops.advance_booking(b,0,'fixture/tech-1','TECHNICIAN','PICKED_UP',NULL,'Skip assignment'); RAISE EXCEPTION 'Invalid transition allowed'; EXCEPTION WHEN check_violation THEN NULL; END;
 PERFORM service_ops.advance_booking(b,0,'fixture/dispatch','DISPATCHER','ASSIGNED',t1,'Assign technician');
 BEGIN PERFORM service_ops.advance_booking(b,1,'fixture/tech-2','TECHNICIAN','PICKED_UP',NULL,'Wrong technician'); RAISE EXCEPTION 'Wrong technician allowed'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN PERFORM service_ops.advance_booking(b,0,'fixture/tech-1','TECHNICIAN','PICKED_UP',NULL,'Stale request'); RAISE EXCEPTION 'Stale version allowed'; EXCEPTION WHEN serialization_failure THEN NULL; END;
 PERFORM service_ops.advance_booking(b,1,'fixture/tech-1','TECHNICIAN','PICKED_UP',NULL,'Vehicle collected');
 PERFORM service_ops.advance_booking(b,2,'fixture/tech-1','TECHNICIAN','INSPECTING',NULL,'Inspection started');
 PERFORM service_ops.advance_booking(b,3,'fixture/tech-1','TECHNICIAN','ESTIMATE_PENDING',NULL,'Inspection completed');
 BEGIN PERFORM service_ops.advance_booking(b,4,'fixture/tech-1','TECHNICIAN','REPAIRING',NULL,'Unauthorized repair'); RAISE EXCEPTION 'Repair allowed'; EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN UPDATE service_ops.booking_event SET note='changed' WHERE booking_id=b; RAISE EXCEPTION 'Event update allowed'; EXCEPTION WHEN check_violation THEN NULL; END;
 IF NOT EXISTS(SELECT 1 FROM service_ops.booking WHERE id=b AND status='ESTIMATE_PENDING' AND version=4) OR (SELECT count(*) FROM service_ops.booking_event WHERE booking_id=b)<>5 THEN RAISE EXCEPTION 'Booking history mismatch'; END IF;
END $$;
ROLLBACK;
