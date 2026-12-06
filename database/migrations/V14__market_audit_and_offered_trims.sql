-- V14: source-content review of the remaining V10 observations, plus factual configurations offered at dated events.
CREATE TEMP TABLE audit_batch(source_key text,make text,model text,yr smallint,url text,decision text,note text) ON COMMIT DROP;
INSERT INTO audit_batch VALUES
('SKODA_2021_KUSHAQ','Skoda','Kushaq',2021,'https://www.skoda-auto.co.in/news/news-detail/skoda-auto-india-initiates-its-new-era-with-the-all-new-kylaq','SUPPORTED','October 2024 India release identifies the Kushaq as the first India 2.0 launch and dates its debut to 2021.'),
('SKODA_2022_SLAVIA','Skoda','Slavia',2022,'https://www.skoda-auto.co.in/news/news-detail/skoda-auto-india-initiates-its-new-era-with-the-all-new-kylaq','PARTIAL','October 2024 release dates the Slavia platform expansion to 2022; exact launch event is not explicitly stated.'),
('SKODA_2025_LINEUP','Skoda','Kodiaq',2025,'https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure','SUPPORTED','April 2025 India release identifies Kodiaq in its launch or domestic sales context.'),
('SKODA_2025_LINEUP','Skoda','Kylaq',2025,'https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure','SUPPORTED','April 2025 India release identifies Kylaq in its launch or domestic sales context.'),
('SKODA_2025_LINEUP','Skoda','Kushaq',2025,'https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure','SUPPORTED','April 2025 India release identifies Kushaq in its launch or domestic sales context.'),
('SKODA_2025_LINEUP','Skoda','Slavia',2025,'https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure','SUPPORTED','April 2025 India release identifies Slavia in its launch or domestic sales context.'),
('SKODA_2024_SUPERB','Skoda','Superb',2024,'https://www.skoda-auto.co.in/news/news-detail/skoda-india-unveils-new-kylaq','SUPPORTED','November 2024 release explicitly lists Superb among four models offered in India.'),
('NISSAN_2019_KICKS','Nissan','Kicks',2019,'https://global.nissannews.com/en/releases/nissan-launches-the-new-kicks-in-india','UNREACHABLE','Source returned a JavaScript robot-verification challenge; content not independently retrieved in this audit.'),
('NISSAN_2014_TERRANO','Nissan','Terrano',2014,'https://global.nissannews.com/en/releases/fiscal-year-2013-financial-results-media-conference-remarks-from-ceo-carlos-ghosn','UNREACHABLE','Retrieval could not access the cited fiscal-results page; no claim confirmed from its content.'),
('DATSUN_2014_GO','Datsun','GO',2014,'https://global.nissannews.com/en/releases/fiscal-year-2013-financial-results-media-conference-remarks-from-ceo-carlos-ghosn','UNREACHABLE','Retrieval could not access the cited fiscal-results page; no claim confirmed from its content.'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india','SUPPORTED','August 4, 2025 corporate announcement identifies Hector among earlier India introductions; not a continuous availability claim.'),
('MG_2025_ANNIVERSARY','MG','ZS EV',2025,'https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india','SUPPORTED','August 4, 2025 corporate announcement identifies ZS EV among earlier India introductions; not a continuous availability claim.'),
('MG_2025_ANNIVERSARY','MG','Gloster',2025,'https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india','SUPPORTED','August 4, 2025 corporate announcement identifies Gloster among earlier India introductions; not a continuous availability claim.'),
('MG_2025_ANNIVERSARY','MG','Astor',2025,'https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india','SUPPORTED','August 4, 2025 corporate announcement identifies Astor among earlier India introductions; not a continuous availability claim.'),
('MG_2025_ANNIVERSARY','MG','Comet EV',2025,'https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india','SUPPORTED','August 4, 2025 corporate announcement identifies Comet EV among earlier India introductions; not a continuous availability claim.'),
('MG_2025_ANNIVERSARY','MG','Windsor EV',2025,'https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india','SUPPORTED','August 4, 2025 corporate announcement identifies Windsor EV among earlier India introductions; not a continuous availability claim.'),
('MG_2024_WINDSOR','MG','Windsor EV',2024,'https://www.mgmotor.co.in/media-center/newsroom/mg-windsor-to-disrupt-the-car-industry','SUPPORTED','September 11, 2024 announcement identifies the India launch and electric propulsion.'),
('CITROEN_2024_BASALT','Citroen','Basalt',2024,'https://ds-prod.citroen.in/node/1032','SUPPORTED','Release body and release-date field confirm August 17, 2024 India launch; unrelated template date is not used.'),
('CITROEN_2024_AIRCROSS','Citroen','Aircross',2024,'https://ds-prod.citroen.in/node/1091','SUPPORTED','September 27, 2024 release announces updated Aircross identity and India offering; not its original debut.'),
('BYD_2024_SEAL','BYD','Seal',2024,'https://bydautoindia.com/news/byd-india-enters-the-luxury-electric-sedan-segment-with-the-byd-seal','UNREACHABLE','JavaScript-only page; release content could not be independently retrieved.'),
('BYD_2024_LINEUP','BYD','Atto 3',2024,'https://bydautoindia.com/news/byd-seal-accelerates-to-500-bookings-within-15-days-in-india','UNREACHABLE','JavaScript-only page; release content could not be independently retrieved.'),
('BYD_2024_LINEUP','BYD','e6',2024,'https://bydautoindia.com/news/byd-seal-accelerates-to-500-bookings-within-15-days-in-india','UNREACHABLE','JavaScript-only page; release content could not be independently retrieved.');
DO $$ BEGIN
 IF (SELECT count(*) FROM audit_batch)<>22 OR EXISTS(SELECT 1 FROM audit_batch a WHERE (SELECT count(*) FROM catalogue.vehicle_market_observation o JOIN catalogue.vehicle_model v ON v.id=o.model_id JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id WHERE o.source_key=a.source_key AND m.name=a.make AND v.name=a.model AND o.observed_year=a.yr AND o.source_url=a.url)<>1) THEN RAISE EXCEPTION 'Audit target mismatch'; END IF;
END $$;
INSERT INTO catalogue.market_evidence_audit(observation_id,source_url_snapshot,decision,evidence_note)
SELECT o.id,a.url,a.decision,a.note FROM audit_batch a JOIN catalogue.manufacturer m ON m.name=a.make JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=a.model JOIN catalogue.vehicle_market_observation o ON o.model_id=v.id AND o.source_key=a.source_key AND o.observed_year=a.yr AND o.source_url=a.url;
INSERT INTO catalogue.powertrain_observation(market_observation_id,engine_code,engine_label,fuel,transmission_label)
SELECT o.id,NULL,p.engine,p.fuel,p.gear FROM (VALUES
('SKODA_2025_LINEUP','Skoda','Kodiaq',2025,'2.0 TSI','PETROL','7-speed DSG'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'1.5 L turbo petrol','PETROL','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'1.5 L turbo petrol','PETROL','CVT'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'2.0 L diesel','DIESEL','Manual')
) p(source_key,make,model,yr,engine,fuel,gear) JOIN catalogue.manufacturer m ON m.name=p.make JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=p.model JOIN catalogue.vehicle_market_observation o ON o.model_id=v.id AND o.source_key=p.source_key AND o.observed_year=p.yr;
-- Offered trims only. No generation dates, exact engine codes, or VIN fitment asserted.
INSERT INTO catalogue.variant_observation(market_observation_id,generation_label,trim_name,fuel_label,engine_label,transmission_label)
SELECT o.id,p.gen,p.trim,p.fuel,p.engine,p.gear FROM (VALUES
('SKODA_2025_LINEUP','Skoda','Kodiaq',2025,'Second generation','Sportline','PETROL','2.0 TSI','7-speed DSG'),
('SKODA_2025_LINEUP','Skoda','Kodiaq',2025,'Second generation','Selection L&K','PETROL','2.0 TSI','7-speed DSG'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Style','PETROL','1.5 L turbo petrol','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Shine Pro','PETROL','1.5 L turbo petrol','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Shine Pro','PETROL','1.5 L turbo petrol','CVT'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Shine Pro','DIESEL','2.0 L diesel','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Select Pro','PETROL','1.5 L turbo petrol','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Select Pro','PETROL','1.5 L turbo petrol','CVT'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Smart Pro','PETROL','1.5 L turbo petrol','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Smart Pro','DIESEL','2.0 L diesel','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Sharp Pro','PETROL','1.5 L turbo petrol','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Sharp Pro','PETROL','1.5 L turbo petrol','CVT'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','BLACKSTORM','PETROL','1.5 L turbo petrol','CVT'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','BLACKSTORM','DIESEL','2.0 L diesel','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','SNOWSTORM','PETROL','1.5 L turbo petrol','CVT'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','SNOWSTORM','DIESEL','2.0 L diesel','Manual'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'Not specified','Savvy Pro','PETROL','1.5 L turbo petrol','CVT')
) p(source_key,make,model,yr,gen,trim,fuel,engine,gear) JOIN catalogue.manufacturer m ON m.name=p.make JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=p.model JOIN catalogue.vehicle_market_observation o ON o.model_id=v.id AND o.source_key=p.source_key AND o.observed_year=p.yr;
