-- Public factual reference discovery only. Commercial feed rights remain pending.
INSERT INTO catalogue.data_source(code,name,homepage) VALUES
('MARUTI_GENUINE_PUBLIC','Maruti Suzuki Genuine Parts','https://www.marutisuzuki.com/genuine-parts/'),
('AUTOROX','Autorox developer API','https://www.autorox.ai/developers-api'),
('TECDOC_IN','TecAlliance India','https://tecallianceindia.com/web-service-api/')
ON CONFLICT(code) DO NOTHING;

CREATE TABLE catalogue.oem_part_reference (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 source_id bigint NOT NULL REFERENCES catalogue.data_source,
 manufacturer_name text NOT NULL,
 part_number text NOT NULL CHECK(part_number=upper(btrim(part_number)) AND part_number<>''),
 part_name text NOT NULL CHECK(btrim(part_name)<>''),
 component_id bigint NOT NULL REFERENCES catalogue.component_master,
 source_url text NOT NULL CHECK(source_url LIKE 'https://%'),
 recorded_on date NOT NULL,
 UNIQUE(source_id,manufacturer_name,part_number)
);
INSERT INTO catalogue.oem_part_reference(source_id,manufacturer_name,part_number,part_name,component_id,source_url,recorded_on)
SELECT s.id,'Maruti Suzuki',v.number,v.name,m.id,v.url,DATE '2026-12-05'
FROM (VALUES
('16510M86J00','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m86j00'),
('16510M68K20','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m68k20'),
('16510M86J20','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m86j20'),
('16510M65L10','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m65l10'),
('16510M68K10','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m68k10'),
('16510M62M00','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m62m00'),
('16510M83M00','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m83m00'),
('16510M55K00','Oil filter','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m55k00'),
('16510M68K00','Oil filter assembly','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/filter-assembly-oil/16510m68k00'),
('16510-61A32','Oil filter assembly','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/filter-assembly-oil/16510-61a32'),
('16510M65L20','Oil filter assembly','LUBRICATION_ENGINE_OIL_CIRCUIT_OIL_FILTER','https://www.marutisuzuki.com/genuine-parts/filter-assembly-oil/16510m65l20'),
('55810M50S00','Brake pad set','BRAKES_DISC_BRAKES_BRAKE_PAD_SET','https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55810m50s00'),
('55810M55R01','Brake pad set','BRAKES_DISC_BRAKES_BRAKE_PAD_SET','https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55810m55r01'),
('55810M75J30','Brake pad set','BRAKES_DISC_BRAKES_BRAKE_PAD_SET','https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55810m75j30'),
('55311M55T00','Front brake disc','BRAKES_DISC_BRAKES_BRAKE_DISC','https://www.marutisuzuki.com/genuine-parts/disc-front-brake/55311m55t00'),
('43511M74L00','Brake drum','BRAKES_DRUM_BRAKES_BRAKE_DRUM','https://www.marutisuzuki.com/genuine-parts/brake-drum/43511m74l00')
) v(number,name,component_code,url)
JOIN catalogue.component_master m ON m.code=v.component_code
JOIN catalogue.data_source s ON s.code='MARUTI_GENUINE_PUBLIC'
ON CONFLICT DO NOTHING;
CREATE INDEX oem_part_reference_number_idx ON catalogue.oem_part_reference(part_number);
CREATE VIEW catalogue.oem_reference_discovery AS
SELECT r.id,r.manufacturer_name,r.part_number,r.part_name,c.code AS component_code,r.source_url,r.recorded_on,
s.permission_status AS feed_permission,'REFERENCE_ONLY'::text AS fitment_status
FROM catalogue.oem_part_reference r JOIN catalogue.component_master c ON c.id=r.component_id
JOIN catalogue.data_source s ON s.id=r.source_id;

-- Approved source records may enter review queues; no automatic catalogue publication.
CREATE TABLE catalogue.part_intake (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 source_record_id bigint NOT NULL UNIQUE REFERENCES catalogue.source_record,
 manufacturer_name text NOT NULL CHECK(btrim(manufacturer_name)<>''),
 part_number text NOT NULL CHECK(part_number=upper(btrim(part_number)) AND part_number<>''),
 part_name text NOT NULL CHECK(btrim(part_name)<>''),
 component_id bigint NOT NULL REFERENCES catalogue.component_master,
 kind text NOT NULL CHECK(kind IN ('GENUINE','OES','AFTERMARKET','UNKNOWN')),
 submitted_by name NOT NULL DEFAULT session_user,
 submitted_at timestamptz NOT NULL DEFAULT now(),
 decision text NOT NULL DEFAULT 'PENDING' CHECK(decision IN ('PENDING','ACCEPTED_FOR_CURATION','REJECTED')),
 reviewed_by name, reviewed_at timestamptz, review_note text,
 CHECK(decision='PENDING' OR (reviewed_by IS NOT NULL AND reviewed_by<>submitted_by AND reviewed_at IS NOT NULL AND nullif(btrim(review_note),'') IS NOT NULL))
);
CREATE TABLE catalogue.fitment_intake (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 source_record_id bigint NOT NULL UNIQUE REFERENCES catalogue.source_record,
 part_id bigint NOT NULL REFERENCES catalogue.spare_part,
 configuration_id bigint NOT NULL REFERENCES catalogue.vehicle_configuration,
 applicability_note text NOT NULL CHECK(btrim(applicability_note)<>''),
 submitted_by name NOT NULL DEFAULT session_user,
 submitted_at timestamptz NOT NULL DEFAULT now(),
 decision text NOT NULL DEFAULT 'PENDING' CHECK(decision IN ('PENDING','ACCEPTED_FOR_CURATION','REJECTED')),
 reviewed_by name, reviewed_at timestamptz, review_note text,
 CHECK(decision='PENDING' OR (reviewed_by IS NOT NULL AND reviewed_by<>submitted_by AND reviewed_at IS NOT NULL AND nullif(btrim(review_note),'') IS NOT NULL))
);
CREATE FUNCTION catalogue.guard_intake() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,catalogue AS $$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM catalogue.source_record r JOIN catalogue.data_source s ON s.id=r.source_id WHERE r.id=NEW.source_record_id AND s.permission_status='APPROVED') THEN
   RAISE EXCEPTION 'Source not approved for intake' USING ERRCODE='23514';
 END IF;
 IF TG_OP='INSERT' THEN
   IF NEW.decision<>'PENDING' OR NEW.reviewed_by IS NOT NULL OR NEW.reviewed_at IS NOT NULL OR NEW.review_note IS NOT NULL THEN
     RAISE EXCEPTION 'New intake must be pending' USING ERRCODE='23514';
   END IF;
   NEW.submitted_by=session_user;
   NEW.submitted_at=now();
 ELSE
   IF OLD.decision<>'PENDING' OR NEW.decision='PENDING' OR session_user=OLD.submitted_by
     OR (to_jsonb(NEW)-ARRAY['decision','reviewed_by','reviewed_at','review_note']) IS DISTINCT FROM (to_jsonb(OLD)-ARRAY['decision','reviewed_by','reviewed_at','review_note']) THEN
     RAISE EXCEPTION 'Review requires a separate reviewer and immutable submitted evidence' USING ERRCODE='23514';
   END IF;
   NEW.reviewed_by=session_user;
   NEW.reviewed_at=now();
 END IF;
 IF TG_TABLE_NAME='fitment_intake' THEN
   IF NOT EXISTS (SELECT 1 FROM catalogue.spare_part p JOIN catalogue.source_record r ON r.id=p.source_record_id JOIN catalogue.data_source s ON s.id=r.source_id WHERE p.id=NEW.part_id AND p.status='VERIFIED' AND s.permission_status='APPROVED')
     OR NOT EXISTS (SELECT 1 FROM catalogue.vehicle_configuration c JOIN catalogue.source_record r ON r.id=c.source_record_id JOIN catalogue.data_source s ON s.id=r.source_id WHERE c.id=NEW.configuration_id AND c.status='VERIFIED' AND s.permission_status='APPROVED') THEN
     RAISE EXCEPTION 'Fitment intake needs verified part and configuration identities' USING ERRCODE='23514';
   END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER part_intake_guard BEFORE INSERT OR UPDATE ON catalogue.part_intake FOR EACH ROW EXECUTE FUNCTION catalogue.guard_intake();
CREATE TRIGGER fitment_intake_guard BEFORE INSERT OR UPDATE ON catalogue.fitment_intake FOR EACH ROW EXECUTE FUNCTION catalogue.guard_intake();
-- Queue decisions are not a fitment authorization and cannot publish records.
REVOKE ALL ON catalogue.part_intake,catalogue.fitment_intake FROM PUBLIC;
