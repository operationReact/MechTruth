-- Independently sourced manufacturer facts; not client workbook content.
-- LAUNCH includes facelift/relaunch; LAUNCHED_BY_YEAR is cumulative evidence only.
CREATE TEMP TABLE oem_expansion(source_key text,make text,model text,yr smallint,basis text,url text) ON COMMIT DROP;
INSERT INTO oem_expansion VALUES
('VW_2015_BEETLE','Volkswagen','Beetle',2015,'LAUNCH','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('VW_2016_AMEO','Volkswagen','Ameo',2016,'LAUNCH','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('VW_2017_LINEUP','Volkswagen','Passat',2017,'LAUNCH','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('VW_2017_LINEUP','Volkswagen','Tiguan',2017,'LAUNCH','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('VW_2020_TROC','Volkswagen','T-Roc',2020,'LAUNCH','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('VW_2021_TAIGUN','Volkswagen','Taigun',2021,'LAUNCH','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('VW_2022_VIRTUS','Volkswagen','Virtus',2022,'LAUNCH','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('VW_2019_POLO','Volkswagen','Polo',2019,'LAUNCHED_BY_YEAR','https://www.volkswagen.co.in/en/volkswagen-brand/brand-experience/about-us.html'),
('SKODA_2021_KUSHAQ','Skoda','Kushaq',2021,'LAUNCH','https://www.skoda-auto.co.in/news/news-detail/skoda-auto-india-initiates-its-new-era-with-the-all-new-kylaq'),
('SKODA_2022_SLAVIA','Skoda','Slavia',2022,'LAUNCH','https://www.skoda-auto.co.in/news/news-detail/skoda-auto-india-initiates-its-new-era-with-the-all-new-kylaq'),
('SKODA_2025_LINEUP','Skoda','Kodiaq',2025,'OFFERED','https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure'),
('SKODA_2025_LINEUP','Skoda','Kylaq',2025,'OFFERED','https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure'),
('SKODA_2025_LINEUP','Skoda','Kushaq',2025,'OFFERED','https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure'),
('SKODA_2025_LINEUP','Skoda','Slavia',2025,'OFFERED','https://www.skoda-auto.co.in/news/news-detail/skoda-kodiaq-second-generation-4x4-suv-enters-india-with-luxury-and-sportiness-in-equal-measure'),
('SKODA_2024_SUPERB','Skoda','Superb',2024,'OFFERED','https://www.skoda-auto.co.in/news/news-detail/skoda-india-unveils-new-kylaq'),
('HYUNDAI_2017_VERNA','Hyundai','Verna',2017,'LAUNCH','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Grand i10 Nios',2019,'LAUNCH','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Kona Electric',2019,'LAUNCH','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Venue',2019,'LAUNCH','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Elantra',2019,'LAUNCH','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('HYUNDAI_2019_LAUNCHES','Hyundai','Santro',2019,'LAUNCH','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('HYUNDAI_2020_AURA','Hyundai','Aura',2020,'LAUNCH','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('HYUNDAI_2020_GRAND_I10','Hyundai','Grand i10',2020,'OFFERED','https://www.hyundai.com/in/en/hyundai-story/hyundai-motor-india/history-2016-2022'),
('NISSAN_2019_KICKS','Nissan','Kicks',2019,'LAUNCH','https://global.nissannews.com/en/releases/nissan-launches-the-new-kicks-in-india'),
('NISSAN_2024_MAGNITE','Nissan','Magnite',2024,'LAUNCH','https://www.nissan.in/latest-news/new-nissan-magnite-launched-at-special-introductory-price.html'),
('NISSAN_2014_TERRANO','Nissan','Terrano',2014,'LAUNCHED_BY_YEAR','https://global.nissannews.com/en/releases/fiscal-year-2013-financial-results-media-conference-remarks-from-ceo-carlos-ghosn'),
('DATSUN_2014_GO','Datsun','GO',2014,'LAUNCHED_BY_YEAR','https://global.nissannews.com/en/releases/fiscal-year-2013-financial-results-media-conference-remarks-from-ceo-carlos-ghosn'),
('MG_2025_ANNIVERSARY','MG','Hector',2025,'LAUNCHED_BY_YEAR','https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india'),
('MG_2025_ANNIVERSARY','MG','ZS EV',2025,'LAUNCHED_BY_YEAR','https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india'),
('MG_2025_ANNIVERSARY','MG','Gloster',2025,'LAUNCHED_BY_YEAR','https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india'),
('MG_2025_ANNIVERSARY','MG','Astor',2025,'LAUNCHED_BY_YEAR','https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india'),
('MG_2025_ANNIVERSARY','MG','Comet EV',2025,'LAUNCHED_BY_YEAR','https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india'),
('MG_2025_ANNIVERSARY','MG','Windsor EV',2025,'LAUNCHED_BY_YEAR','https://www.mgmotor.co.in/media-center/newsroom/mg-motor-marks-6-glorious-years-in-india'),
('MG_2024_WINDSOR','MG','Windsor EV',2024,'LAUNCH','https://www.mgmotor.co.in/media-center/newsroom/mg-windsor-to-disrupt-the-car-industry'),
('CITROEN_2024_BASALT','Citroen','Basalt',2024,'LAUNCH','https://ds-prod.citroen.in/node/1032'),
('CITROEN_2024_AIRCROSS','Citroen','Aircross',2024,'LAUNCH','https://ds-prod.citroen.in/node/1091'),
('JEEP_2024_LINEUP','Jeep','Wrangler',2024,'OFFERED','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants'),
('JEEP_2024_LINEUP','Jeep','Compass',2024,'OFFERED','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants'),
('JEEP_2024_LINEUP','Jeep','Meridian',2024,'OFFERED','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants'),
('JEEP_2024_LINEUP','Jeep','Grand Cherokee',2024,'OFFERED','https://www.media.stellantis.com/in-en/jeep/press/jeep-introduces-the-all-new-2025-meridian-with-updated-features-more-variants'),
('JEEP_2025_TRAIL','Jeep','Compass',2025,'OFFERED','https://www.media.stellantis.com/in-en/jeep/press/jeep-india-launches-compass-and-meridian-trail-editions-with-exclusive-jeep-trust-ownership-program'),
('JEEP_2025_TRAIL','Jeep','Meridian',2025,'OFFERED','https://www.media.stellantis.com/in-en/jeep/press/jeep-india-launches-compass-and-meridian-trail-editions-with-exclusive-jeep-trust-ownership-program'),
('BYD_2024_SEAL','BYD','Seal',2024,'LAUNCH','https://bydautoindia.com/news/byd-india-enters-the-luxury-electric-sedan-segment-with-the-byd-seal'),
('BYD_2024_LINEUP','BYD','Atto 3',2024,'OFFERED','https://bydautoindia.com/news/byd-seal-accelerates-to-500-bookings-within-15-days-in-india'),
('BYD_2024_LINEUP','BYD','e6',2024,'OFFERED','https://bydautoindia.com/news/byd-seal-accelerates-to-500-bookings-within-15-days-in-india');
INSERT INTO catalogue.manufacturer(name) SELECT DISTINCT make FROM oem_expansion ON CONFLICT DO NOTHING;
INSERT INTO catalogue.vehicle_model(manufacturer_id,name)
SELECT DISTINCT m.id,e.model FROM oem_expansion e JOIN catalogue.manufacturer m ON m.name=e.make ON CONFLICT DO NOTHING;
INSERT INTO catalogue.vehicle_market_observation(model_id,observed_year,evidence_kind,source_key,source_url)
SELECT v.id,e.yr,e.basis,e.source_key,e.url FROM oem_expansion e JOIN catalogue.manufacturer m ON m.name=e.make JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=e.model ON CONFLICT DO NOTHING;
