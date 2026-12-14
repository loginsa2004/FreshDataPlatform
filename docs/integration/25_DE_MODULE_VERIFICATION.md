# 25 Data Engineering Module Verification Matrix

**Authoritative blueprint:** `Data_Engineering_AZ_Complete_Plan_ENGLISH.pdf`, Version 1.2 (Library document, 13 pages).\
**Audit target:** `loginsa2004/FreshDataPlatform` branch `integration/unified-data-engineering`.\
**Secondary source:** `loginsa2004/ArcaP` main.\
**Scope boundary:** NILA and COLOSSUS Engine are not part of this integration and remain untouched.

**Blueprint source limitation:** `Data_Engineering_AZ_Complete_Plan_ENGLISH.pdf` is not present in the GitHub tree at this audit HEAD. The module names/responsibilities below are retained from the existing matrix, but could not be independently checked against the PDF under the GitHub-only source constraint.

## Status rules

- **PARTIAL** — relevant source/configuration exists, but one or more interface, security, test, runtime or acceptance requirements remain.
- **NOT EVIDENCED** — no sufficient implementation evidence was found for the module's minimum responsibility.
- **PASS** — may be assigned only after requirements, interfaces, schemas, error handling, security, tests, documentation, versioning and acceptance evidence all pass. No module is currently marked PASS.

The module names and IDs below reproduce the exact DE-001 through DE-025 list in the user's A–Z Blueprint. This replaces the earlier provisional taxonomy.

## Canonical DE-001 to DE-025 matrix

| ID | Exact module | Minimum responsibility (blueprint) | Repository evidence | Status | Remaining acceptance work |
|---|---|---|---|---|---|
| DE-001 | Source Registry | Register sources, owners, endpoints, and classifications. | `src/ingestion/common/source_config.py`, `schema/domains/`, dbt source YAML, `shared/job_connectors/registry.py` | PARTIAL | Establish one versioned registry for all source types with owner, endpoint reference, classification, approval, lifecycle and health; validate duplicate/unknown sources. |
| DE-002 | Connector Framework | Provide API, file, and database connectors. | `shared/job_connectors/connectors/` (RSS/sitemap), `src/ingestion/source_sp1/`, existing pipeline ingestion code, Airbyte API integration DAG | PARTIAL | Normalize API/file/database connector interfaces, auth contracts, pagination, checkpoints, retries, rate limits, schema discovery and connector contract tests. Verify a real source sync. |
| DE-003 | Authentication | Handle credentials, tokens, and secret references. | Keycloak, `ops/portal-api/app.py`, `src/ingestion/source_sp1/auth.py`, environment-based secrets, Airbyte application-token flow | PARTIAL | Centralize secret references; validate token expiry/refresh, rotation/revocation, service identities, MFA, least privilege and no secret leakage in logs. |
| DE-004 | Ingestion Engine | Run batch ingestion, schedules, and retries. | `dags/`, `src/ingestion/`, `pipelines/`, `scripts/minio/ingest_minio.py`, `airflow/dags/airbyte_sync.py` | PARTIAL | Run a real source through ingest → raw storage; prove checkpoints, retries, backfill, idempotency, row counts, rejected-record handling and recovery. |
| DE-005 | Schema Registry | Manage schema versions, compatibility, and drift. | `datahub-schema-registry` and Kafka service in Compose; `schema/`; dbt source/model YAML | PARTIAL | Register real schemas, enforce compatibility modes, test breaking/non-breaking evolution, drift alerts, consumer compatibility and replay. A service declaration is not proof of registry policy. |
| DE-006 | Raw Storage Manager | Manage Bronze/raw storage, partitions, and retention. | MinIO service, `shared/job_connectors/raw_store.py`, `dbt/models/bronze/`, ingestion helpers | PARTIAL | Verify object naming, source immutability, partition layout, lifecycle/retention, encryption, access policies, versioning and recovery. Existing raw payload helper writes local files, not a full central raw-storage manager. |
| DE-007 | Data Validation | Validate schemas and field-level rules. | `scripts/platform/validators.py`, `schema/`, dbt YAML tests, CI YAML/TOML validation | PARTIAL | Add/run source-to-model contract tests, type/range/null/foreign-key checks, drift validation and invalid-record quarantine. |
| DE-008 | Data Cleaning | Handle nulls, normalization, and deduplication. | `scripts/platform/clean_data.py`, dbt staging models, connector normalization helpers, and guarded cleanup helper | PARTIAL | Implement tested, non-destructive cleaning transforms, deterministic deduplication, null policies, data lineage and quarantine. `scripts/platform/clean_data.py` is now disabled by default and requires explicit opt-in plus a named MinIO bucket allow-list; it remains a cleanup utility, not a cleaning engine. |
| DE-009 | Transformation Engine | Run reusable transformations and business rules. | dbt project with bronze/silver/gold/staging/marts, imported ArcaP models, Spark pipelines | PARTIAL | Verify PostgreSQL and Dremio targets separately; compile/build all supported models, test business rules, incremental behavior and reconciliation. |
| DE-010 | Pipeline Orchestrator | Manage dependencies, schedules, retries, and run history. | Apache Airflow, DAGs, scheduler, DataHub DAG, manual Airbyte sync DAG | PARTIAL | Prove schedule execution, dependency ordering, retries, backfill, concurrency, SLA notifications, cancellation and run-history retention. |
| DE-011 | Warehouse | Store curated analytical data. | PostgreSQL warehouse, `arcap-postgres`, Dremio, dbt marts and warehouse DDL | PARTIAL | Run migrations and builds, validate isolation/roles/indexes/performance, test workload and verify backup/restore. |
| DE-012 | Data Quality Engine | Manage rules, scores, thresholds, and quarantine. | `schema/data_quality_rules.yaml`, `scripts/quality/run_data_quality.py`, `tests/data_quality/`, dbt tests and quality report models | PARTIAL | Execute every configured rule against representative data; persist scores/history, verify thresholds, quarantine, alert routing, owner decision and reprocessing. |
| DE-013 | Metadata Catalogue | Manage dataset descriptions, owners, and glossary. | DataHub services, `scripts/catalog/`, `schema/glossary.yaml`, domain owner/classification metadata; OpenMetadata service definitions | PARTIAL | Run metadata ingestion and validate dataset discovery, ownership, glossary, classification, search, updates and deletion lifecycle. |
| DE-014 | Lineage Engine | Track source-to-target data lineage. | OpenLineage provider in Airflow image, dbt artifacts, `dags/datahub_governance_sync.py` | PARTIAL | Generate lineage from real ingestion/dbt runs and verify end-to-end upstream/downstream graph and impact analysis. The current manual DataHub DAG is illustrative, not full automated lineage proof. |
| DE-015 | Master Data Engine | Manage golden records and entity matching. | ArcaP Phase-3 customer comparison models, customer dimensions and quality reports | PARTIAL | Implement deterministic entity resolution, match confidence, survivorship, golden-record store, stewardship review, merge/unmerge and audit. Comparison reports alone do not satisfy MDM. |
| DE-016 | Access Control | Enforce RBAC/ABAC and least privilege. | Keycloak, portal JWT authorization, Kubernetes RBAC, warehouse grants/RLS scripts, negative SSO tests | PARTIAL | Test roles across API, Airflow, warehouse, MinIO, catalog and Dremio; prove deny-by-default, tenant isolation, least privilege, service-account scope and access recertification. |
| DE-017 | Audit Engine | Record who did what, when, and against which dataset. | Security/application logs and operational observability only; no central audit event contract, tamper-evident store, or audit query implementation found in the audited tree. | NOT EVIDENCED | Implement and test a structured actor/resource/action/time/result contract, tamper-evident retention, access review and audit queries. |
| DE-018 | Data API Gateway | Provide controlled access to approved data products. | `ops/portal-api/`, Keycloak JWT checks, SSO gateway and API authorization tests | PARTIAL | Add explicit data-product scopes, schema/version contracts, rate limits, pagination, audit, tenant isolation, data classification enforcement and consumer tests. |
| DE-019 | Reporting Dataset Builder | Create BI-ready datasets and semantic definitions. | dbt marts, `scripts/superset/`, dashboard SQL/config and reporting models | PARTIAL | Verify trusted semantic definitions, metrics consistency, dashboard row-level security, freshness and business UAT. |
| DE-020 | Observability Engine | Monitor freshness, volume, failures, latency, and alerts. | Prometheus, Grafana, Loki, Tempo, OpenTelemetry, Alertmanager, `shared/observability.py` | PARTIAL | Verify scrape targets, pipeline/data freshness and volume metrics, trace/log correlation, alert delivery, SLOs, incident runbooks and failure drills. |
| DE-021 | Backup Manager | Manage scheduled, encrypted, versioned backups. | No backup manager, schedule, integrity test or backup workflow appears in the audited tree; `SECURITY.md` states only a control requirement. | NOT EVIDENCED | Implement encrypted/versioned database and object-store backups, retention, separate credentials, scheduling, monitoring and integrity tests. |
| DE-022 | Recovery Manager | Manage restore workflows and recovery evidence. | No restore orchestration, recovery workflow or recovery drill evidence appears in the audited tree. | NOT EVIDENCED | Implement point-in-time/database/object restore, recovery approval, isolated restore tests, measured RPO/RTO and evidence retention. |
| DE-023 | Cost Monitor | Track storage, compute, query, and service costs. | Prometheus/Grafana and infrastructure metrics are operational observability; no cost, billing, budget, or showback implementation appears in the audited tree. | NOT EVIDENCED | Add cost dimensions by environment/customer/service, resource usage collection, budgets, alerts, showback/chargeback and monthly reconciliation. |
| DE-024 | CI/CD Pipeline | Automate builds, tests, releases, and rollback support. | GitHub Actions workflows, schema/security checks, new `unified-integration-ci.yml`, local validator | PARTIAL | Extend CI to all module acceptance tests, Dremio target, integration/E2E, security scans and deployment artifacts; define signed releases, environment promotion and tested rollback. The current integration CI passed source/config, Compose-config and dbt deps/parse gates only. |
| DE-025 | Admin Console | Provide configuration, health, user, and audit views. | React frontend pages (`Dashboard.jsx`, `Directory.jsx`, `ServiceMap.jsx`, `Documentation.jsx`), portal API and Keycloak | PARTIAL | Verify actual admin workflows for source/configuration management, health, users/roles and audit search; enforce admin authorization and test every action. Existing dashboard/service pages alone do not prove the full Admin Console. |

## Integration changes added during this audit

- Added `airflow/dags/airbyte_sync.py`: manual-only Airbyte sync trigger and polling through the supported public API. It requires explicit endpoint, application credentials and connection ID; it does not start syncs when unconfigured.
- Added `docs/integration/AIRBYTE_INTEGRATION.md`: supported `abctl` deployment boundary. Historical ArcaP Airbyte Compose overlays remain excluded because they contain static credentials, stale network/database references and are not the current supported deployment method.
- Added `postgres/init-unified/01-business-demo.sql`: synthetic development fixtures for customers, orders, MinIO-origin comparison customers and sales. The initializer runs only on a fresh PostgreSQL data volume.
- Replaced the zero-row `stg_minio_sales.sql` placeholder with the synthetic `public.minio_sales_simulation` relation. This is a PostgreSQL-backed development fixture, not a physical MinIO ingestion.
- Added `docs/integration/DREMIO_SOURCE_SETUP.md`: exact manual Dremio source-registration contract for `PostgreSQL_BusinessDB` and `elasticsearch`.
- Added `docs/integration/DATA_ENGINEERING_AZ_BLUEPRINT_CROSSWALK.md`: complete service-catalogue, 12 responsibility areas, architecture, security/governance, customer lifecycle, first-foundation acceptance and repository-structure mapping.

## Known runtime blockers

1. Dremio must be configured with source `PostgreSQL_BusinessDB` pointed at `arcap-postgres:5432` and source `elasticsearch` pointed at `openmetadata-elasticsearch:9200`; verify actual relation/index mappings.
2. Physical MinIO data-source/VDS and production ingestion are not yet proven. The sales rows currently come from a synthetic PostgreSQL fixture.
3. Elasticsearch indices `application_logs`, `user_events`, and `performance_metrics` need approved fixture or live data before their dbt models can run.
4. Airbyte must be installed separately with `abctl`, its application credentials and a real connection must be configured, and a live sync must be reconciled. It is not a Compose service.
5. Existing PostgreSQL volumes will not replay the new init script; apply a deliberate migration after inspecting current data. Never delete persistent volumes as a shortcut.
6. Airbyte AI/RAG service family is not integrated. Its source code has wildcard CORS, default credentials and a fail-open optional guard path that require a separate security/licensing hardening review. NILA and COLOSSUS Engine remain out of scope and untouched.
7. DE-017, DE-021, DE-022 and DE-023 have no sufficient implementation evidence.
8. The complete customer delivery lifecycle, approval gates, pricing, managed-service operation and customer UAT are not code-complete.

## CI evidence and merge gate

The latest six-job `Unified Integration CI` run passed on code commit
`9c63e3daaf0ce6acff86e439c18d2ca047ccbc73`.
[View the successful GitHub Actions run](https://github.com/loginsa2004/FreshDataPlatform/actions/runs/49189479229).

Verified gates:
- Python compile across `airflow/`, `dags/`, `ops/`, `pipelines/`,
  `shared/`, `scripts/`, `src/` and `tests/`;
- TOML/YAML parsing, shell syntax and focused cleanup/credential safety tests;
- Docker Compose configuration and loopback-only published-port validation;
- PostgreSQL dbt dependency installation and profile/project parse;
- Dremio `dbt-core 1.11.17` + `dbt-dremio 1.11.0` compatibility and target parse;
- PostgreSQL 16 fixture bootstrap run twice, with row-count and
  referential-integrity assertions;
- digest-pinned Chainguard MinIO server/client startup, Bronze bucket creation,
  upload of all five imported ArcaP sample files and object verification;
- canonical 19 shared paths verified to exist and differ from FreshDataPlatform
  main.

This is source/configuration and local fixture evidence, not a live
whole-platform PASS. It does not prove Dremio source registration or model
execution, a real Airbyte sync, production MinIO ingestion, Elasticsearch
source/index readiness, Kubernetes rollout, backup/restore or customer
acceptance.

**No module is PASS. No PR or final merge is authorized by this report.** Continue on this integration branch only; keep both source `main` branches unchanged and keep NILA/COLOSSUS Engine untouched.
