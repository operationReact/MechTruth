-- Independently recorded factual observations from OEM publications.
-- Observed dates are not inferred production dates or model years.
CREATE TEMP TABLE expansion(source_key text, make text, model text, yr smallint, basis text, url text) ON COMMIT DROP;
INSERT INTO expansion VALUES
('MARUTI_ERTIGA_2012','Maruti Suzuki','Ertiga',2012,'LAUNCH','https://www.marutisuzuki.com/corporate/media/press-releases/2012/april/maruti-suzuki-unveils-indias-first-life-utility-vehicle-ertiga'),
('MARUTI_SALES_2014','Maruti Suzuki','Alto',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Wagon R',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Swift',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Ritz',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Celerio',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Dzire',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','SX4',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Ciaz',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Gypsy',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Grand Vitara',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_SALES_2014','Maruti Suzuki','Ertiga',2014,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2014/december/maruti-suzuki-sales-in-november-2014'),
('MARUTI_BALENO_2015','Maruti Suzuki','Baleno',2015,'LAUNCH','https://www.marutisuzuki.com/corporate/media/press-releases/2015/october/global-launch-of-premium-hatchback-baleno'),
('MARUTI_SALES_2016','Maruti Suzuki','Alto',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Wagon R',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Swift',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Ritz',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Celerio',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Baleno',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Dzire',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Ciaz',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Gypsy',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','S-Cross',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Grand Vitara',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_SALES_2016','Maruti Suzuki','Ertiga',2016,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2016/february/maruti-suzuki-sales-in-january-2016'),
('MARUTI_NEXA_2017','Maruti Suzuki','Ciaz',2017,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2017/march/popular-sedan-ciaz-now-to-be-sold-exclusively-through-nexa'),
('MARUTI_NEXA_2017','Maruti Suzuki','Ignis',2017,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2017/march/popular-sedan-ciaz-now-to-be-sold-exclusively-through-nexa'),
('MARUTI_NEXA_2017','Maruti Suzuki','Baleno',2017,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2017/march/popular-sedan-ciaz-now-to-be-sold-exclusively-through-nexa'),
('MARUTI_NEXA_2017','Maruti Suzuki','S-Cross',2017,'OFFERED','https://www.marutisuzuki.com/corporate/media/press-releases/2017/march/popular-sedan-ciaz-now-to-be-sold-exclusively-through-nexa'),
('MARUTI_JIMNY_2023','Maruti Suzuki','Jimny',2023,'LAUNCH','https://www.marutisuzuki.com/corporate/media/press-releases/2023/june/take-the-road-less-travelled-with-the-iconic-jimny'),
('MARUTI_INVICTO_2023','Maruti Suzuki','Invicto',2023,'LAUNCH','https://www.marutisuzuki.com/corporate/media/press-releases/2023/july/maruti-suzuki-launches-the-invicto-a-new-era-of-luxury-starting'),
('MARUTI_VICTORIS_2025','Maruti Suzuki','Victoris',2025,'LAUNCH','https://www.marutisuzuki.com/corporate/media/press-releases/2025/september/maruti-suzuki-launches-the-all-new-victoris'),
('MARUTI_EVITARA_2026','Maruti Suzuki','e Vitara',2026,'LAUNCH','https://www.marutisuzuki.com/corporate/media/press-releases/2026/february/india-goes-electric-with-maruti-suzuki-e-vitara-introductory-baas-price-starts'),
('TOYOTA_2012_LINEUP','Toyota','Innova',2012,'OFFERED','https://www.toyotabharat.com/news/2012/toyota-launches-the-all-new-innova-and-fortuner-at-delhi-auto-expo-2012.html'),
('TOYOTA_2012_LINEUP','Toyota','Fortuner',2012,'OFFERED','https://www.toyotabharat.com/news/2012/toyota-launches-the-all-new-innova-and-fortuner-at-delhi-auto-expo-2012.html'),
('TOYOTA_2012_LINEUP','Toyota','Etios',2012,'OFFERED','https://www.toyotabharat.com/news/2012/toyota-launches-the-all-new-innova-and-fortuner-at-delhi-auto-expo-2012.html'),
('TOYOTA_2012_LINEUP','Toyota','Etios Liva',2012,'OFFERED','https://www.toyotabharat.com/news/2012/toyota-launches-the-all-new-innova-and-fortuner-at-delhi-auto-expo-2012.html'),
('TOYOTA_2012_LINEUP','Toyota','Corolla Altis',2012,'OFFERED','https://www.toyotabharat.com/news/2012/toyota-launches-the-all-new-innova-and-fortuner-at-delhi-auto-expo-2012.html'),
('TOYOTA_ETIOS_2013','Toyota','Etios',2013,'OFFERED','https://www.toyotabharat.com/news/2013/toyota-introduces-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2013','Toyota','Etios Liva',2013,'OFFERED','https://www.toyotabharat.com/news/2013/toyota-introduces-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2014','Toyota','Etios',2014,'OFFERED','https://www.toyotabharat.com/news/2014/toyota-kirloskar-motor-launches-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2014','Toyota','Etios Liva',2014,'OFFERED','https://www.toyotabharat.com/news/2014/toyota-kirloskar-motor-launches-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2014','Toyota','Etios Cross',2014,'OFFERED','https://www.toyotabharat.com/news/2014/toyota-kirloskar-motor-launches-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2014','Toyota','Corolla Altis',2014,'OFFERED','https://www.toyotabharat.com/news/2014/toyota-kirloskar-motor-launches-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2014','Toyota','Camry',2014,'OFFERED','https://www.toyotabharat.com/news/2014/toyota-kirloskar-motor-launches-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2014','Toyota','Innova',2014,'OFFERED','https://www.toyotabharat.com/news/2014/toyota-kirloskar-motor-launches-the-all-new-etios-and-etios-liva.html'),
('TOYOTA_ETIOS_2014','Toyota','Fortuner',2014,'OFFERED','https://www.toyotabharat.com/news/2014/toyota-kirloskar-motor-launches-the-all-new-etios-and-etios-liva.html'),
('HONDA_2016','Honda','Brio',2016,'SALES','https://www.hondacarindia.com/press-release/honda-cars-india-ltd-registers-domestic-sales-of-10071-units-in-december-2016'),
('HONDA_2016','Honda','Jazz',2016,'SALES','https://www.hondacarindia.com/press-release/honda-cars-india-ltd-registers-domestic-sales-of-10071-units-in-december-2016'),
('HONDA_2016','Honda','Amaze',2016,'SALES','https://www.hondacarindia.com/press-release/honda-cars-india-ltd-registers-domestic-sales-of-10071-units-in-december-2016'),
('HONDA_2016','Honda','City',2016,'SALES','https://www.hondacarindia.com/press-release/honda-cars-india-ltd-registers-domestic-sales-of-10071-units-in-december-2016'),
('HONDA_2016','Honda','Mobilio',2016,'SALES','https://www.hondacarindia.com/press-release/honda-cars-india-ltd-registers-domestic-sales-of-10071-units-in-december-2016'),
('HONDA_2016','Honda','CR-V',2016,'SALES','https://www.hondacarindia.com/press-release/honda-cars-india-ltd-registers-domestic-sales-of-10071-units-in-december-2016'),
('FORD_2018','Ford','EcoSport',2018,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2018/compact-utility-vehicle-ford-freestyle/'),
('FORD_2018','Ford','Figo',2018,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2018/compact-utility-vehicle-ford-freestyle/'),
('FORD_2018','Ford','Aspire',2018,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2018/compact-utility-vehicle-ford-freestyle/'),
('FORD_2018','Ford','Endeavour',2018,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2018/compact-utility-vehicle-ford-freestyle/'),
('FORD_2018','Ford','Mustang',2018,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2018/compact-utility-vehicle-ford-freestyle/'),
('FORD_2018','Ford','Freestyle',2018,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2018/compact-utility-vehicle-ford-freestyle/'),
('FORD_2018_FIESTA','Ford','Fiesta',2018,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2018/ford-india-celebrates-one-million-customer-milestone/'),
('FORD_2019','Ford','EcoSport',2019,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2019/ford-india-introduces-new-endeavour/'),
('FORD_2019','Ford','Figo',2019,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2019/ford-india-introduces-new-endeavour/'),
('FORD_2019','Ford','Aspire',2019,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2019/ford-india-introduces-new-endeavour/'),
('FORD_2019','Ford','Endeavour',2019,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2019/ford-india-introduces-new-endeavour/'),
('FORD_2019','Ford','Mustang',2019,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2019/ford-india-introduces-new-endeavour/'),
('FORD_2019','Ford','Freestyle',2019,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2019/ford-india-introduces-new-endeavour/'),
('FORD_2020','Ford','EcoSport',2020,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2020/figo-freestyle-aspire/'),
('FORD_2020','Ford','Figo',2020,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2020/figo-freestyle-aspire/'),
('FORD_2020','Ford','Aspire',2020,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2020/figo-freestyle-aspire/'),
('FORD_2020','Ford','Endeavour',2020,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2020/figo-freestyle-aspire/'),
('FORD_2020','Ford','Mustang',2020,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2020/figo-freestyle-aspire/'),
('FORD_2020','Ford','Freestyle',2020,'OFFERED','https://www.india.ford.com/about-ford/media/newsroom/2020/figo-freestyle-aspire/'),
('RENAULT_2012','Renault','Duster',2012,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2012','Renault','Scala',2012,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2012','Renault','Fluence',2012,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2012','Renault','Pulse',2012,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2014','Renault','Koleos',2014,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2016','Renault','Kwid',2016,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2016','Renault','Lodgy',2016,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2016','Renault','Duster',2016,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2017','Renault','Kwid',2017,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2017','Renault','Duster',2017,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2017','Renault','Captur',2017,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2018','Renault','Kwid',2018,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2018','Renault','Captur',2018,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2019','Renault','Kwid',2019,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2019','Renault','Duster',2019,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2019','Renault','Triber',2019,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2020','Renault','Triber',2020,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2024','Renault','Kiger',2024,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2024','Renault','Triber',2024,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('RENAULT_2024','Renault','Kwid',2024,'OFFERED','https://www.renault.co.in/discover-renault/renault-in-india.html'),
('TATA_TIAGO_2016','Tata Motors','Tiago',2016,'LAUNCH','https://www.tatamotors.com/press-releases/tata-tiago-crosses-1-lakh-bookings/'),
('TATA_TIGOR_2018','Tata Motors','Tigor',2018,'OFFERED','https://www.tatamotors.com/press-releases/tata-motors-launches-the-all-new-tigor/'),
('TATA_HARRIER_2019','Tata Motors','Harrier',2019,'LAUNCH','https://www.tatamotors.com/press-releases/tata-harrier-2020-product-details/'),
('TATA_BS6_2020','Tata Motors','Tiago',2020,'OFFERED','https://www.tatamotors.com/press-releases/26343/'),
('TATA_BS6_2020','Tata Motors','Tigor',2020,'OFFERED','https://www.tatamotors.com/press-releases/26343/'),
('TATA_BS6_2020','Tata Motors','Nexon',2020,'OFFERED','https://www.tatamotors.com/press-releases/26343/'),
('TATA_DARK_2024','Tata Motors','Nexon',2024,'OFFERED','https://www.tatamotors.com/press-releases/tata-motors-flagship-dark-series-now-available-in-its-new-suvs/'),
('TATA_DARK_2024','Tata Motors','Nexon EV',2024,'OFFERED','https://www.tatamotors.com/press-releases/tata-motors-flagship-dark-series-now-available-in-its-new-suvs/'),
('TATA_DARK_2024','Tata Motors','Harrier',2024,'OFFERED','https://www.tatamotors.com/press-releases/tata-motors-flagship-dark-series-now-available-in-its-new-suvs/'),
('TATA_DARK_2024','Tata Motors','Safari',2024,'OFFERED','https://www.tatamotors.com/press-releases/tata-motors-flagship-dark-series-now-available-in-its-new-suvs/'),
('TATA_HARRIER_2020','Tata Motors','Harrier',2020,'OFFERED','https://www.tatamotors.com/press-releases/tata-motors-launches-harrier-xt/'),
('MAHINDRA_TUV_2019','Mahindra','TUV300',2019,'OFFERED','https://www.mahindra.com/news-room/press-release/en/mahindra-launches-facelift-of-its-compact-suv-the-bold-new-tuv300'),
('MAHINDRA_MARAZZO_2018','Mahindra','Marazzo',2018,'LAUNCH','https://www.mahindra.com/news-room/press-release/en/mahindra-unveils-the-marazzo-globally-engineered-with-a-bold-design'),
('MAHINDRA_ALTURAS_2018','Mahindra','Alturas G4',2018,'LAUNCH','https://www.mahindra.com/news-room/press-release/en/mahindra-launches-the-alturas-g4-a-luxury-suv-to-redefine-the-high-end-suv-segment'),
('MAHINDRA_XUV300_2019','Mahindra','XUV300',2019,'LAUNCH','https://www.mahindra.com/news-room/press-release/en/mahindra-launches-the-stylish-and-thrilling-new-xuv300'),
('MAHINDRA_XUV700_2021','Mahindra','XUV700',2021,'LAUNCH','https://www.mahindra.com/news-room/press-release/en/mahindra-launches-all-new-global-suv-xuv700-starting-from-rupees-11-point-99-lakh'),
('MAHINDRA_SCORPION_2022','Mahindra','Scorpio-N',2022,'LAUNCH','https://www.mahindra.com/news-room/press-release/en/mahindra-launches-the-game-changing-all-new-scorpio-n-the-bigdaddyofsuvs-starts-at-inr-11-point-99-lakh'),
('DATSUN_REDI_2016','Datsun','redi-GO',2016,'LAUNCH','https://global.nissannews.com/en/releases/datsun-india-launches-more-powerful-redi-go-10l'),
('HYUNDAI_EXTER_2023','Hyundai','Exter',2023,'MANUAL_COVERAGE','https://www.hyundai.com/in/en/connect-to-service/hyundai-service/owners-manual');
INSERT INTO catalogue.manufacturer(name) SELECT DISTINCT make FROM expansion ON CONFLICT DO NOTHING;
INSERT INTO catalogue.vehicle_model(manufacturer_id,name)
SELECT DISTINCT m.id,e.model FROM expansion e JOIN catalogue.manufacturer m ON m.name=e.make ON CONFLICT DO NOTHING;
INSERT INTO catalogue.vehicle_market_observation(model_id,observed_year,evidence_kind,source_key,source_url)
SELECT v.id,e.yr,e.basis,e.source_key,e.url FROM expansion e JOIN catalogue.manufacturer m ON m.name=e.make JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id AND v.name=e.model ON CONFLICT DO NOTHING;
-- Distinguish same trim and transmission with different fuel/engine labels.
ALTER TABLE catalogue.variant_observation ADD COLUMN engine_label text;
DO $$ DECLARE c text; BEGIN
 SELECT conname INTO STRICT c FROM pg_constraint WHERE conrelid='catalogue.variant_observation'::regclass AND contype='u';
 EXECUTE format('ALTER TABLE catalogue.variant_observation DROP CONSTRAINT %I',c);
END $$;
ALTER TABLE catalogue.variant_observation ADD CONSTRAINT variant_observation_identity UNIQUE NULLS NOT DISTINCT
(market_observation_id,generation_label,trim_name,transmission_label,fuel_label,engine_label);
INSERT INTO catalogue.variant_observation(market_observation_id,generation_label,trim_name,transmission_label,fuel_label,engine_label)
SELECT o.id,'2015 India launch',t.trim,'5MT',e.fuel,e.engine FROM catalogue.vehicle_market_observation o
CROSS JOIN (VALUES ('Sigma'),('Delta'),('Zeta'),('Alpha')) t(trim)
CROSS JOIN (VALUES ('Petrol','1.2L VVT'),('Diesel','1.3L DDiS 190')) e(fuel,engine)
WHERE o.source_key='MARUTI_BALENO_2015'
UNION ALL SELECT o.id,'2015 India launch','Delta','CVT','Petrol','1.2L VVT' FROM catalogue.vehicle_market_observation o WHERE o.source_key='MARUTI_BALENO_2015'
UNION ALL SELECT o.id,'2023 India five-door launch',t.trim,g.gearbox,'Petrol','1.5L K-series'
FROM catalogue.vehicle_market_observation o CROSS JOIN (VALUES ('Zeta'),('Alpha')) t(trim) CROSS JOIN (VALUES ('5MT'),('4AT')) g(gearbox)
WHERE o.source_key='MARUTI_JIMNY_2023'
ON CONFLICT DO NOTHING;
-- Explicitly show gaps; no completeness percentage without a denominator.
CREATE VIEW catalogue.india_observation_year_coverage AS
SELECT y.year, count(DISTINCT o.model_id) AS observed_models, count(o.id) AS evidence_records,
count(DISTINCT v.manufacturer_id) AS observed_manufacturers
FROM generate_series(2012,2026) y(year)
LEFT JOIN catalogue.vehicle_market_observation o ON o.observed_year=y.year
LEFT JOIN catalogue.vehicle_model v ON v.id=o.model_id
GROUP BY y.year;
