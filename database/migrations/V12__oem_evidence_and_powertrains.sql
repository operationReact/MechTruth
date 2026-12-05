-- Source checks performed against public OEM pages on 2026-12-05.
CREATE TEMP TABLE reviewed_market_claim(source_key text,manufacturer text,model text,yr smallint,url text,decision text,note text) ON COMMIT DROP;
INSERT INTO reviewed_market_claim VALUES
('VW_2015_BEETLE','Volkswagen','Beetle','2015','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','2015 history entry identifies the 21st-century Beetle launch.'),
('VW_2016_AMEO','Volkswagen','Ameo','2016','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','2016 India timeline records the Ameo introduction.'),
('VW_2017_LINEUP','Volkswagen','Passat','2017','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','2017 India timeline explicitly describes a Passat relaunch.'),
('VW_2017_LINEUP','Volkswagen','Tiguan','2017','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','2017 India timeline identifies the Tiguan introduction.'),
('VW_2020_TROC','Volkswagen','T-Roc','2020','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','2020 India timeline records the T-Roc launch.'),
('VW_2021_TAIGUN','Volkswagen','Taigun','2021','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','India timeline distinguishes the 2020 premiere from the 2021 launch.'),
('VW_2022_VIRTUS','Volkswagen','Virtus','2022','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','2022 India timeline records the Virtus launch.'),
('VW_2019_POLO','Volkswagen','Polo','2019','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html','SUPPORTED','Polo India tenth-anniversary reference establishes prior availability by 2019.'),
('HYUNDAI_2017_VERNA','Hyundai','Verna','2017','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','22 Aug 2017 history entry records the next-generation Verna launch.'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Grand i10 Nios','2019','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','20 Aug 2019 history entry records the Nios launch.'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Kona Electric','2019','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','9 Jul 2019 history entry records the Kona Electric launch in India.'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Venue','2019','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','21 May 2019 history entry records the Venue launch.'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Elantra','2019','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','3 Oct 2019 history entry records the refreshed Elantra launch.'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Santro','2019','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','23 Oct 2019 entry is an anniversary-edition launch, not the 2018 new Santro debut.'),
('HYUNDAI_2020_AURA','Hyundai','Aura','2020','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','21 Jan 2020 history entry records the Aura launch.'),
('HYUNDAI_2020_GRAND_I10','Hyundai','Grand i10','2020','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022','SUPPORTED','1 Feb 2020 history entry records opening bookings for BS6 Grand i10.'),
('JEEP_2024_LINEUP','Jeep','Wrangler','2024','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants','SUPPORTED','17 Oct 2024 India release explicitly identifies this model in its domestic lineup.'),
('JEEP_2024_LINEUP','Jeep','Compass','2024','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants','SUPPORTED','17 Oct 2024 India release explicitly identifies this model in its domestic lineup.'),
('JEEP_2024_LINEUP','Jeep','Meridian','2024','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants','SUPPORTED','17 Oct 2024 India release explicitly identifies this model in its domestic lineup.'),
('JEEP_2024_LINEUP','Jeep','Grand Cherokee','2024','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants','SUPPORTED','17 Oct 2024 India release explicitly identifies this model in its domestic lineup.'),
('JEEP_2025_TRAIL','Jeep','Compass','2025','https://www.media.stellantis.com/in-en/jeep/press/jeep-india-launches-compass-and-meridian-trail-editions-with-exclusive-jeep-trust-ownership-program','SUPPORTED','23 Jul 2025 India release identifies this model in the Trail Edition launch.'),
('JEEP_2025_TRAIL','Jeep','Meridian','2025','https://www.media.stellantis.com/in-en/jeep/press/jeep-india-launches-compass-and-meridian-trail-editions-with-exclusive-jeep-trust-ownership-program','SUPPORTED','23 Jul 2025 India release identifies this model in the Trail Edition launch.'),
('NISSAN_2024_MAGNITE','Nissan','Magnite','2024','https://www.nissan.in/latest-news/new-nissan-magnite-launched-at-special-introductory-price.html','SUPPORTED','4 Oct 2024 India release records the facelift launch, distinguishing the December 2020 debut.');
DO $$ BEGIN
 IF (SELECT count(*) FROM reviewed_market_claim)<>23 OR EXISTS(
 SELECT 1 FROM reviewed_market_claim e WHERE (SELECT count(*) FROM catalogue.vehicle_market_observation o JOIN catalogue.vehicle_model v ON v.id=o.model_id JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id WHERE o.source_key=e.source_key AND m.name=e.manufacturer AND v.name=e.model AND o.observed_year=e.yr AND o.source_url=e.url)<>1
 ) THEN RAISE EXCEPTION 'Evidence target mismatch'; END IF;
END $$;
INSERT INTO catalogue.market_evidence_audit(observation_id,source_url_snapshot,decision,evidence_note)
SELECT o.id,e.url,e.decision,e.note FROM reviewed_market_claim e JOIN catalogue.manufacturer m ON m.name=e.manufacturer
JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=e.model
JOIN catalogue.vehicle_market_observation o ON o.model_id=v.id AND o.source_key=e.source_key AND o.observed_year=e.yr AND o.source_url=e.url;
-- Observed OEM powertrain combinations; no trim or build-date inference.
CREATE TABLE catalogue.powertrain_observation (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 market_observation_id bigint NOT NULL REFERENCES catalogue.vehicle_market_observation,
 engine_code text NOT NULL,
 engine_label text NOT NULL,
 fuel text NOT NULL,
 transmission_label text NOT NULL,
 UNIQUE(market_observation_id,engine_code,transmission_label)
);
INSERT INTO catalogue.powertrain_observation(market_observation_id,engine_code,engine_label,fuel,transmission_label)
SELECT o.id,p.code,p.engine,'PETROL',p.gear
FROM catalogue.vehicle_market_observation o JOIN catalogue.vehicle_model v ON v.id=o.model_id JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id
CROSS JOIN (VALUES ('B4D','1.0 L naturally aspirated','Manual'),('B4D','1.0 L naturally aspirated','EZ-Shift AMT'),('HRA0','1.0 L turbo','5-speed manual'),('HRA0','1.0 L turbo','X-Tronic CVT')) p(code,engine,gear)
WHERE m.name='Nissan' AND v.name='Magnite' AND o.source_key='NISSAN_2024_MAGNITE' AND o.observed_year=2024 AND o.source_url='https://www.nissan.in/latest-news/new-nissan-magnite-launched-at-special-introductory-price.html';
CREATE VIEW catalogue.powertrain_discovery AS
SELECT p.id,o.model_id,o.observed_year,p.engine_code,p.engine_label,p.fuel,p.transmission_label,o.source_url,
 w.audit_status,'OBSERVATION_ONLY'::text AS status
FROM catalogue.powertrain_observation p JOIN catalogue.vehicle_market_observation o ON o.id=p.market_observation_id
JOIN catalogue.market_evidence_worklist w ON w.observation_id=o.id;
