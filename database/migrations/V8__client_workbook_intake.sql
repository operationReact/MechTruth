-- Client workbook data remains private and is never published automatically.
CREATE SCHEMA client_intake;
REVOKE ALL ON SCHEMA client_intake FROM PUBLIC;
CREATE TABLE client_intake.import_batch (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 source_sha256 text NOT NULL UNIQUE CHECK(source_sha256 ~ '^[a-f0-9]{64}$'),
 extract_sha256 text NOT NULL CHECK(extract_sha256 ~ '^[a-f0-9]{64}$'),
 source_filename text NOT NULL,
 source_sheet text NOT NULL,
 raw_object_key text NOT NULL,
 row_count integer NOT NULL CHECK(row_count>0),
 received_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE client_intake.vehicle_row (
 batch_id bigint NOT NULL REFERENCES client_intake.import_batch,
 source_id text NOT NULL CHECK(btrim(source_id)<>''),
 sheet_row integer NOT NULL CHECK(sheet_row>=5),
 brand text NOT NULL CHECK(btrim(brand)<>''),
 model_label text NOT NULL CHECK(btrim(model_label)<>''),
 launch_year integer NOT NULL CHECK(launch_year BETWEEN 1885 AND 2026),
 end_year integer CHECK(end_year>=launch_year AND end_year<=2026),
 source_status text NOT NULL CHECK(source_status IN ('Active','Discontinued')),
 raw_cells jsonb NOT NULL CHECK(jsonb_typeof(raw_cells)='array' AND jsonb_array_length(raw_cells)=15),
 PRIMARY KEY(batch_id,source_id), UNIQUE(batch_id,sheet_row),
 CHECK((source_status='Active' AND end_year IS NULL) OR (source_status='Discontinued' AND end_year IS NOT NULL))
);
CREATE VIEW client_intake.reconciliation AS
SELECT r.batch_id,r.source_id,r.sheet_row,r.brand,r.model_label,r.launch_year,r.end_year,r.source_status,
(r.launch_year<=2026 AND coalesce(r.end_year,2026)>=2012) AS in_scope,
(position('/' in r.model_label)>0) AS grouped_name,
CASE WHEN r.launch_year>2026 OR coalesce(r.end_year,2026)<2012 THEN 'OUT_OF_SCOPE'
 WHEN position('/' in r.model_label)>0 THEN 'GROUPED_NAME_REVIEW'
 WHEN matches.n=1 THEN 'EXACT_NAME_MATCH'
 WHEN matches.n>1 THEN 'AMBIGUOUS_MATCH'
 ELSE 'UNMATCHED_REVIEW' END AS reconciliation_status,
CASE WHEN matches.n=1 AND position('/' in r.model_label)=0 THEN matches.id END AS candidate_model_id
FROM client_intake.vehicle_row r
LEFT JOIN LATERAL (SELECT count(*) n,min(v.id) id FROM catalogue.vehicle_model v
JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id
WHERE lower(btrim(m.name))=lower(btrim(r.brand)) AND lower(btrim(v.name))=lower(btrim(r.model_label))) matches ON true;
-- Slash-separated names are review hints ONLY. Do not generate year/engine/trim combinations.
CREATE VIEW client_intake.grouped_name_candidate AS
SELECT r.batch_id,r.source_id,t.ordinality AS token_order,btrim(t.token) AS candidate_name
FROM client_intake.reconciliation r CROSS JOIN LATERAL regexp_split_to_table(r.model_label,'/') WITH ORDINALITY AS t(token,ordinality)
WHERE r.grouped_name AND r.in_scope AND btrim(t.token)<>'';
CREATE VIEW catalogue.client_import_summary AS
SELECT b.id AS batch_id, b.received_at, count(r.source_id) AS staged_rows,
count(DISTINCT r.brand) AS staged_brands,
count(*) FILTER (WHERE r.in_scope) AS in_scope_rows,
count(DISTINCT r.brand) FILTER (WHERE r.in_scope) AS in_scope_brands,
count(*) FILTER (WHERE NOT r.in_scope) AS out_of_scope_rows,
count(*) FILTER (WHERE r.reconciliation_status='EXACT_NAME_MATCH') AS exact_matches,
count(*) FILTER (WHERE r.reconciliation_status='GROUPED_NAME_REVIEW') AS grouped_review,
count(*) FILTER (WHERE r.reconciliation_status IN ('UNMATCHED_REVIEW','AMBIGUOUS_MATCH')) AS unmatched_review,
'STAGING_ONLY'::text AS publication_status
FROM client_intake.import_batch b LEFT JOIN client_intake.reconciliation r ON r.batch_id=b.id GROUP BY b.id,b.received_at;
REVOKE ALL ON ALL TABLES IN SCHEMA client_intake FROM PUBLIC;
