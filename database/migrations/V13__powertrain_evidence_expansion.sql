-- V13: source-backed powertrain observations, not production configurations.
-- Manufacturer marketing names are not exact engine codes.
ALTER TABLE catalogue.powertrain_observation ALTER COLUMN engine_code DROP NOT NULL;
ALTER TABLE catalogue.powertrain_observation ADD CONSTRAINT powertrain_label_identity UNIQUE(market_observation_id,engine_label,fuel,transmission_label);
CREATE TEMP TABLE new_powertrain_source(source_key text,make text,model text,url text,note text) ON COMMIT DROP;
INSERT INTO new_powertrain_source VALUES
('V13_SWIFT_2024_PETROL','Maruti Suzuki','Swift','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/ms-launches-epic-new-swift-with-all-new-z-series-engine','May 2024 India launch describes the fourth-generation 1197 cc Z-Series engine and AGS option.'),
('V13_SWIFT_2024_CNG','Maruti Suzuki','Swift','https://www.marutisuzuki.com/corporate/media/press-releases/2024/september/epic-new-swift-s-cng','September 2024 India launch confirms the Z-Series S-CNG and five-speed manual gearbox.'),
('V13_DZIRE_2024','Maruti Suzuki','Dzire','https://www.marutisuzuki.com/corporate/media/press-releases/2024/november/maruti-suzuki-launches-all-new-dzire-unmatched-style-unrivalled-performance','November 2024 India launch specifies petrol MT and AGS and S-CNG five-speed manual.'),
('V13_XUV3XO_2024','Mahindra','XUV 3XO','https://www.mahindra.com/news-room/press-release/en/mahindra-launches-the-xuv-3xo-the-new-disruptor-in-compact-suvs','29 April 2024 India launch table specifies two petrol engines with 6MT or 6AT and diesel with 6MT or AutoSHIFT+.');
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM new_powertrain_source s WHERE (SELECT count(*) FROM catalogue.vehicle_model v JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id WHERE v.name=s.model AND m.name=s.make)<>1) THEN RAISE EXCEPTION 'Powertrain target identity mismatch'; END IF;
END $$;
INSERT INTO catalogue.vehicle_market_observation(model_id,observed_year,evidence_kind,source_key,source_url)
SELECT v.id,2024,'LAUNCH',s.source_key,s.url FROM new_powertrain_source s JOIN catalogue.manufacturer m ON m.name=s.make JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=s.model;
INSERT INTO catalogue.market_evidence_audit(observation_id,source_url_snapshot,decision,evidence_note)
SELECT o.id,s.url,'SUPPORTED',s.note FROM new_powertrain_source s JOIN catalogue.vehicle_market_observation o ON o.source_key=s.source_key AND o.source_url=s.url AND o.observed_year=2024;
INSERT INTO catalogue.powertrain_observation(market_observation_id,engine_code,engine_label,fuel,transmission_label)
SELECT o.id,NULL,p.engine_label,p.fuel,p.transmission FROM (VALUES
('V13_SWIFT_2024_PETROL','Z-Series 1.2 L','PETROL','AGS'),
('V13_SWIFT_2024_CNG','Z-Series 1.2 L','CNG','5-speed manual'),
('V13_DZIRE_2024','Z-Series 1.2 L','PETROL','Manual'),
('V13_DZIRE_2024','Z-Series 1.2 L','PETROL','AGS'),
('V13_DZIRE_2024','Z-Series 1.2 L','CNG','5-speed manual'),
('V13_XUV3XO_2024','1.2 L mStallion TCMPFi','PETROL','6-speed manual'),
('V13_XUV3XO_2024','1.2 L mStallion TCMPFi','PETROL','6-speed AISIN automatic'),
('V13_XUV3XO_2024','1.2 L mStallion TGDi','PETROL','6-speed manual'),
('V13_XUV3XO_2024','1.2 L mStallion TGDi','PETROL','6-speed AISIN automatic'),
('V13_XUV3XO_2024','1.5 L turbo diesel CRDe','DIESEL','6-speed manual'),
('V13_XUV3XO_2024','1.5 L turbo diesel CRDe','DIESEL','6-speed AutoSHIFT+')
) p(source_key,engine_label,fuel,transmission) JOIN catalogue.vehicle_market_observation o ON o.source_key=p.source_key AND o.observed_year=2024;
