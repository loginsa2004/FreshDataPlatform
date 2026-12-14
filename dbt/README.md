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
- PostgreSQL: `dbt-postgres` with its compatible dbt-core release.
- Dremio Software: `dbt-core 1.11.x` with `dbt-dremio 1.11.x`
  (the Dremio extra in `pyproject.toml` pins this supported minor line).

The Dremio adapter is not compatible with arbitrary dbt-core releases. Keep
its adapter/core pair aligned; CI separately installs the Dremio 1.11 adapter
pair and parses the Dremio target. Dremio profile keys and version support are
documented by the [Dremio dbt adapter guide](https://docs.dremio.com/current/data-products/deploy-with-dbt/).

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

With Dremio running and a Dremio profile output configured (and after
registering the sources in `../docs/integration/DREMIO_SOURCE_SETUP.md`):

```bash
dbt debug --project-dir dbt --profiles-dir dbt --target dremio
dbt deps --project-dir dbt --profiles-dir dbt
dbt parse --project-dir dbt --profiles-dir dbt --target dremio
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


## Imported ArcaP model set and prerequisites

The unified project now contains the ArcaP model family alongside the existing
FreshDataPlatform medallion models. The imported set comprises 20 SQL models,
six model/source YAML files, and five singular Phase-3 data tests:

- Staging: customer/order normalization plus Elasticsearch logs, events, and
  metrics; MinIO customer and sales staging.
- Marts: customer dimensions, orders, MinIO sales, business overview, and
  platform-health facts.
- Phase 3: PostgreSQL-vs-MinIO customer comparison, customer 360, data-quality
  report, all-in-one/detailed/result views, and the associated tests.

### Required source setup — not yet runtime-verified

The imported SQL expects Dremio sources/spaces that are not automatically
created by dbt:

- `PostgreSQL_BusinessDB` with `public.customers`, `public.orders`,
  `public.minio_customers_simulation`, and `public.minio_sales_simulation`.
  The unified `postgres/init-unified/01-business-demo.sql` creates synthetic
  development fixtures for these tables on a fresh ArcaP PostgreSQL volume.
- `elasticsearch` with `application_logs._doc`, `user_events._doc`, and
  `performance_metrics._doc` for the platform-health models.
- A real MinIO-backed Dremio source/VDS is still required for physical
  object-store ingestion. The current `stg_minio_sales.sql` reads the
  PostgreSQL-backed synthetic `minio_sales_simulation` fixture so the model
  family is no longer a zero-row placeholder; this is not production MinIO
  ingestion.

The file `../dremio/scripts/setup.sql` creates only the small Dremio `raw`
customer/order demonstration tables. It does **not** create the external
PostgreSQL or Elasticsearch Dremio sources above. The PostgreSQL init script
runs only on an empty data volume; existing volumes require a reviewed
migration and must not be deleted to force initialization.

Do not run the imported models against production data until these sources,
permissions, and schemas are provisioned and verified. Run dbt parse/compile
for each adapter first, then execute the five Phase-3 tests against controlled
sample fixtures. A successful parse alone does not establish data correctness.
