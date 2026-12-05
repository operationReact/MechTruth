-- Observations are evidence of Indian-market identity, not production dates or fitment.
CREATE TABLE catalogue.vehicle_market_observation (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 model_id bigint NOT NULL REFERENCES catalogue.vehicle_model,
 observed_year smallint NOT NULL CHECK(observed_year BETWEEN 2012 AND 2026),
 evidence_kind text NOT NULL CHECK(evidence_kind IN ('OFFERED','SALES','LAUNCH','MANUAL_COVERAGE','LAUNCHED_BY_YEAR')),
 source_key text NOT NULL,
 source_url text NOT NULL CHECK(source_url LIKE 'https://%'),
 market char(2) NOT NULL DEFAULT 'IN' CHECK(market='IN'),
 UNIQUE(model_id, observed_year, evidence_kind, source_key)
);
CREATE TABLE catalogue.variant_observation (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 market_observation_id bigint NOT NULL REFERENCES catalogue.vehicle_market_observation,
 generation_label text NOT NULL,
 trim_name text NOT NULL,
 fuel_label text,
 transmission_label text NOT NULL,
 UNIQUE(market_observation_id,generation_label,trim_name,transmission_label)
);
CREATE VIEW catalogue.market_discovery_counts AS
SELECT observed_year, count(DISTINCT model_id) AS observed_models,
 count(*) AS evidence_records FROM catalogue.vehicle_market_observation GROUP BY observed_year;
