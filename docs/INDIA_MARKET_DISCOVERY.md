# Indian-market discovery pilot
This batch is a small factual seed, not a full 15-year dataset. It records 33 distinct model families from 7 brands, 35 source-linked observations, and six Honda Amaze trim/transmission observations. An observation is not a model year, build date, generation interval or fitment; LAUNCHED_BY_YEAR is cumulative evidence only. Do not derive model-year availability or part compatibility from this table. Historical coverage remains incomplete.

TCO India (https://huggingface.co/datasets/bhavabhuthi/tco-india) explicitly limits its compilation to non-commercial research and education; do not use it for production ingestion. Evaluate the original Apache-2.0 sales dataset separately and check actual licence and terms. Obtain authorized OEM or provider feeds before commercial bulk import. No bulk scraped dataset is committed.

Production apply: use Flyway with the existing database/migrations directory from an authorized private-network migration runner. Never expose RDS publicly. Run database/tests/market_discovery.sql after applying V3/V4; the test is intended for the initial pilot only, before verified configurations are introduced.
