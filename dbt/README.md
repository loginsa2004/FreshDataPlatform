# Unified dbt Transformation Layer

This dbt project unifies the transformation conventions used by FreshDataPlatform
and ArcaP while retaining their distinct model families and warehouse adapters.
It supports the medallion layers (bronze/silver/gold) and the staging/intermediate/
marts organization. It does not imply that every model is portable across adapters:
validate adapter-specific SQL and materializations per target.

## Model organization

- `models/bronze/`: source-aligned ingestion normalization (`brz_*`).
- `models/silver/`: enrichment and conformance (`slv_*`).
- `models/gold/`: curated dimensions and facts (`dim_*`, `fct_*`).
- `models/staging/`: raw-source cleaning and standardization (`stg_*`).
- `models/intermediate/`: reusable business transformations (`int_*`).
- `models/marts/`: analytics-ready serving models.
- `seeds/`, `snapshots/`, `macros/`, and `tests/`: shared dbt assets.

FreshDataPlatform's canonical `odp_staffing_demand` models and seed verification
flow remain supported. ArcaP's Dremio staging/mart models and phase-3 comparison
model configuration remain represented. Keep source-specific models and tests
in their existing directories until their SQL has been verified on each target.

## Adapter and profile configuration

Install the adapter matching the target warehouse:
- PostgreSQL: `dbt-postgres`
- Dremio: `dbt-dremio`

Configure a local, untracked `profiles.yml` for profile
`unified_data_engineering` with a PostgreSQL output and a Dremio output.
Do not commit credentials. The selected output must match the installed adapter;
a single invocation targets one adapter/warehouse at a time.

## Local PostgreSQL verification

From repository root, with the warehouse running and a PostgreSQL profile configured:

```bash
docker compose up -d warehouse
.venv/bin/dbt debug --project-dir dbt --profiles-dir dbt
.venv/bin/dbt deps --project-dir dbt --profiles-dir dbt
.venv/bin/dbt seed --project-dir dbt --profiles-dir dbt --full-refresh
.venv/bin/dbt parse --project-dir dbt --profiles-dir dbt
.venv/bin/dbt compile --project-dir dbt --profiles-dir dbt --vars '{use_seed_data: true}'
.venv/bin/dbt run --project-dir dbt --profiles-dir dbt --vars '{use_seed_data: true}'
.venv/bin/dbt test --project-dir dbt --profiles-dir dbt --vars '{use_seed_data: true}'
```

## Dremio verification

With Dremio running and a Dremio profile output configured:

```bash
dbt debug --project-dir dbt --profiles-dir dbt
dbt deps --project-dir dbt --profiles-dir dbt
dbt parse --project-dir dbt --profiles-dir dbt
dbt compile --project-dir dbt --profiles-dir dbt --target dremio
```

Run Dremio models selectively after checking adapter-specific SQL, source
relations, `dremio_space` configuration, and supported materializations. Do not
assume PostgreSQL-only macros or SQL compile unchanged for Dremio.

## Package management and lock file

`packages.yml` pins `dbt_utils` 1.3.3, retaining FreshDataPlatform's newer
existing pin. Run `dbt deps` using the project's supported dbt runtime to
regenerate and verify `package-lock.yml`; never hand-edit its hash.

## Documentation and lineage

Generate docs with `dbt docs generate` after successful parse/compile and
serve them using the platform's configured docs service. See
[Data Ingestion Guide](../docs/INGESTION_GUIDE.md) and
[Transformation Mapping](TRANSFORMATION_MAPPING.md).
