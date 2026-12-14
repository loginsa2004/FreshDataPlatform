# Dremio source setup for the unified integration

This guide describes the manual source-registration boundary for the unified
Compose stack. The PostgreSQL fixture bootstrap is versioned; Dremio source
registration still requires an administrator to create the sources in the
Dremio UI and verify connectivity.

## 1. Start only after local environment secrets are configured

Copy `.env.template` to an untracked `.env`, replace every required
`REPLACE_WITH_...` value with unique local secrets, and start the stack:

```bash
docker compose up -d arcap-postgres minio openmetadata-elasticsearch dremio
docker compose ps
docker compose logs --tail=100 arcap-postgres dremio
```

The `postgres/init-unified/01-business-demo.sql` script is mounted read-only
into the ArcaP PostgreSQL service. PostgreSQL executes it only when the
`arcap-postgres-data` volume is first initialized. If the volume already
exists, the script is not replayed automatically; inspect the database before
deciding whether to apply the SQL manually. Never delete a persistent volume
to force initialization unless its data is disposable and a backup exists.

The bootstrap creates synthetic development-only tables:
- `public.customers`
- `public.orders`
- `public.minio_customers_simulation`
- `public.minio_sales_simulation`

The last two are explicit demo fixtures. `minio_sales_simulation` is exposed
through PostgreSQL for deterministic development until a real MinIO-backed
Dremio VDS is configured; it is not represented as a live MinIO ingestion.

## 2. Register PostgreSQL source

In Dremio at `http://localhost:9047`, add a PostgreSQL source with:

| Setting | Value |
|---|---|
| Source name | `PostgreSQL_BusinessDB` |
| Host | `arcap-postgres` |
| Port | `5432` |
| Database | value of `ARCAP_POSTGRES_DB` (default `business_db`) |
| User | value of `ARCAP_POSTGRES_USER` |
| Password | value of `ARCAP_POSTGRES_PASSWORD` |

Use the Docker service hostname, not `localhost`, from inside Dremio.
Grant the Dremio account read-only access to the four required relations.
Do not use a PostgreSQL superuser in production.

After registration, verify in Dremio SQL Runner:

```sql
SELECT COUNT(*) FROM PostgreSQL_BusinessDB."public".customers;
SELECT COUNT(*) FROM PostgreSQL_BusinessDB."public".orders;
SELECT COUNT(*) FROM PostgreSQL_BusinessDB."public".minio_customers_simulation;
SELECT COUNT(*) FROM PostgreSQL_BusinessDB."public".minio_sales_simulation;
```

The demo fixture currently contains 5 customers, 5 orders, 4 simulated
MinIO-origin customers and 4 simulated MinIO-origin sales rows.

## 3. Register Elasticsearch source

Add an Elasticsearch source named exactly `elasticsearch`:

| Setting | Value |
|---|---|
| Host | `openmetadata-elasticsearch` |
| Port | `9200` |
| Scheme | `http` (development stack only) |
| Authentication | disabled only for the isolated local Compose network |

The unified Compose service uses the OpenMetadata Elasticsearch container.
It is a single-node development service with security disabled, so it must not
be exposed to an untrusted network. The imported dbt models expect these
indices and fields:

- `application_logs`: `timestamp`, `level`, `service`, `message`,
  `request_id`, `status_code`, `environment`, `host`.
- `user_events`: `timestamp`, `event_type`, `session_id`, `page`,
  `action`, `device`, `browser`, `country`, `referrer`.
- `performance_metrics`: `timestamp`, `metric_type`, `service`,
  `value`, `host`, `environment`.

These indices are not created by the PostgreSQL bootstrap. Ingest approved
synthetic fixtures or connect the approved event/log pipeline before running
`stg_es_*` models. Do not mark Elasticsearch models as runtime-ready until
each index exists and its field mappings match the SQL.

## 4. dbt target and validation sequence

The dbt Dremio profile uses the Dremio Software API port (9047) for the adapter;
the PostgreSQL-compatible SQL/JDBC listener (31010) is a different protocol
port. Do not substitute 31010 into `DREMIO_PORT`.

The dbt profile reads `DREMIO_USE_SSL` and `DREMIO_VERIFY_SSL` as booleans.
For the local HTTP-only Compose service, keep `DREMIO_USE_SSL=false`. Keep
certificate verification enabled (`DREMIO_VERIFY_SSL=true`) whenever TLS is
used. Set verification to false only for a deliberate local self-signed
certificate test; production must use a trusted CA and verification enabled.

After both sources exist:

```bash
dbt deps --project-dir dbt --profiles-dir dbt
dbt parse --project-dir dbt --profiles-dir dbt
dbt compile --project-dir dbt --profiles-dir dbt --target dremio
dbt build --project-dir dbt --profiles-dir dbt --target dremio --select staging+
```

Run the PostgreSQL target separately. A successful parse alone does not prove
that Dremio source registration, SQL dialect, materializations, or data
quality are correct.

## 5. Reset and migration warning

The init script runs only for an empty PostgreSQL data directory. Existing
volumes must be inspected and migrated deliberately. Do not run ArcaP's
historical `postgres/init/02-enrich-business-data.sql` as-is: its assumptions
do not match the base initializer's table/column names. The unified bootstrap
is the reviewed development fixture schema for this integration branch.
