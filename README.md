# MechTruth

Database-first Indian passenger vehicle catalogue (2012–2026 inclusive). Public source code only; no licensed datasets, customer records or credentials.

## Local setup
Install Docker with Compose. Copy `.env.example` to `.env` and set a local password.

```sh
docker compose up -d db
docker compose run --rm migrate
docker compose exec -T db psql -U mechtruth -d mechtruth -v ON_ERROR_STOP=1 < database/tests/smoke.sql
```

PostgreSQL listens on localhost:5433. Production must use separate migration and runtime roles. The initial taxonomy is internally defined, not verified vehicle or part records.

## Ingestion
Install `ingestion/requirements.txt` in a virtual environment. Register an approved data source with documented permission; set `DATABASE_URL` and run `python ingestion/stage.py SOURCE_CODE records.jsonl`. Staging does not publish catalogue records.

## Status
Database scaffold; no authenticated provider feeds or production deployment yet. See docs/ROADMAP.md. Fitment candidates require vehicle-specific production date, VIN/chassis and equipment checks.
