-- Independently transcribed factual model names and launch/market observations.
-- No source prose, images, licensed parts data, or assumed production dates are copied.
CREATE TEMP TABLE pilot_observation(source_key text, make text, model text, yr smallint, basis text, url text) ON COMMIT DROP;
INSERT INTO pilot_observation VALUES
('MARUTI_ARENA_2024','Maruti Suzuki','Wagon R',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','Swift',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','Brezza',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','Dzire',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','Ertiga',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','Eeco',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','Alto K10',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','Celerio',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_ARENA_2024','Maruti Suzuki','S-Presso',2024,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2024/may/maruti-suzuki-inaugurates-3000th-arena-sales-outlet'),
('MARUTI_FRONX_2024','Maruti Suzuki','Fronx',2024,'SALES','https://www.marutisuzuki.com/corporate/media/press-releases/2024/october/fronx-hits-fastest-2-lakh-sales'),
('MARUTI_SWIFT_2018','Maruti Suzuki','Swift',2018,'LAUNCH','https://www.marutisuzuki.com/corporate/media/press-releases/2025/june/4-generations-of-driving-exhilaration-maruti-suzuki-swift-celebrates-20th-anniversary'),
('TOYOTA_2024','Toyota','Innova Hycross',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Urban Cruiser Hyryder',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Hilux',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Urban Cruiser Taisor',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Camry',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Fortuner',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Rumion',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Innova Crysta',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_2024','Toyota','Glanza',2024,'OFFERED','https://www.toyotabharat.com/news/2025/tkm-records-its-highest-ever-calendar-year-sales-in-2024-by-selling-326329-units.html'),
('TOYOTA_HYCROSS_2022','Toyota','Innova Hycross',2022,'LAUNCH','https://www.toyotabharat.com/news/2024/toyota-innova-hycross-surpasses-50000-sales-milestone.html'),
('TATA_PUNCH_2024','Tata Motors','Punch',2024,'SALES','https://www.tatamotors.com/press-releases/tata-punch-becomes-indias-fastest-suv-to-cross-6-lakh-milestone-in-under-4-years-celebrates-with-india-ki-suv-campaign/'),
('HYUNDAI_2024','Hyundai','Creta',2024,'MANUAL_COVERAGE','https://www.hyundai.com/in/en/connect-to-service/hyundai-service/owners-manual'),
('HYUNDAI_2024','Hyundai','i20',2024,'MANUAL_COVERAGE','https://www.hyundai.com/in/en/connect-to-service/hyundai-service/owners-manual'),
('KIA_LAUNCHES_2026','Kia','Seltos',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','Syros',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','Sonet',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','Carens',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','Carnival',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','EV6',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','EV9',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','Carens Clavis',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('KIA_LAUNCHES_2026','Kia','Carens Clavis EV',2026,'LAUNCHED_BY_YEAR','https://www.kia.com/in/discover-kia/news/news-pr/detail.html?id=611'),
('HONDA_AMAZE_2024','Honda','Amaze',2024,'LAUNCH','https://stage.hondacarindia.com/media/press-releases/all-new-3rd-generation-honda-amaze-makes-its-global-debut-in-india'),
('MAHINDRA_3XO_2024','Mahindra','XUV 3XO',2024,'LAUNCH','https://www.mahindra.com/news-room/press-release/en/mahindra-launches-the-xuv-3xo-the-new-disruptor-in-compact-suvs');
INSERT INTO catalogue.manufacturer(name) SELECT DISTINCT make FROM pilot_observation ON CONFLICT DO NOTHING;
INSERT INTO catalogue.vehicle_model(manufacturer_id,name)
SELECT DISTINCT m.id,p.model FROM pilot_observation p JOIN catalogue.manufacturer m ON m.name=p.make ON CONFLICT DO NOTHING;
INSERT INTO catalogue.vehicle_market_observation(model_id,observed_year,evidence_kind,source_key,source_url)
SELECT v.id,p.yr,p.basis,p.source_key,p.url FROM pilot_observation p JOIN catalogue.manufacturer m ON m.name=p.make JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=p.model ON CONFLICT DO NOTHING;
-- Honda explicitly lists all three trim levels with MT and CVT at the 2024 launch.
INSERT INTO catalogue.variant_observation(market_observation_id,generation_label,trim_name,transmission_label)
SELECT o.id,'Third generation',t.trim,g.gearbox
FROM catalogue.vehicle_market_observation o CROSS JOIN (VALUES ('V'),('VX'),('ZX')) t(trim)
CROSS JOIN (VALUES ('Manual'),('CVT')) g(gearbox)
WHERE o.source_key='HONDA_AMAZE_2024' ON CONFLICT DO NOTHING;
