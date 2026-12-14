# Data Engineering A–Z Blueprint Crosswalk

**Authoritative source:** Library file `Data_Engineering_AZ_Complete_Plan_ENGLISH.pdf`, Version 1.2, 13 pages.  
**Audit target:** `integration/unified-data-engineering`  
**Rule:** This crosswalk uses the source blueprint's exact 25 engineering-module IDs and names. It does not replace them with a newly invented taxonomy.

## Executive interpretation

The blueprint is a long-term capability map, not a requirement to launch every service at once. Its stated initial foundation is six capabilities: ingestion, processing, storage, quality, orchestration, and security. The first acceptance gate is one securely connected real source, a repeatable ingest, cleaning/transformation, quality checks, reliable storage, access control, idempotent reruns, failure recovery, a demonstrated restore, and customer-facing evidence.

The repository contains substantial source code for a data platform, but a code directory or Compose service does not prove runtime capability. All module statuses below are evidence-based and remain below PASS until runtime and acceptance evidence is attached.

## 1. Service catalogue — exact 25 services

| # | Blueprint service | Repository evidence | Assessment | Missing acceptance evidence |
|---:|---|---|---|---|
| 01 | Data Assessment | Integration audit, schema/domain definitions, data-quality rules | PARTIAL | Repeatable customer assessment template, source profiling output, risk/cost baseline and approved findings. |
| 02 | Data Architecture | Compose, Kubernetes, Terraform, dbt, Dremio and architecture documentation | PARTIAL | One approved target architecture, ADRs, threat model, resource sizing and tested deployment topology. |
| 03 | Data Ingestion | Airflow DAGs, source adapters, RSS/sitemap connector framework, Airbyte on-demand DAG | PARTIAL | One real authorized connector sync, checkpoint/retry/idempotency evidence and source-to-target reconciliation. |
| 04 | ETL / ELT | dbt medallion models, Spark/pipeline code and imported ArcaP models | PARTIAL | Successful PostgreSQL and Dremio builds/tests with known input/output row counts. |
| 05 | Data Cleaning | dbt staging models and `scripts/platform/clean_data.py` | PARTIAL | Rule-driven normalization/deduplication and quarantine tests. The cleanup helper is now disabled by default and requires explicit local-cleanup opt-in plus a named MinIO bucket allow-list; it is still not a data-cleaning engine. |
| 06 | Data Integration | Airflow, dbt sources, Dremio and Airbyte API boundary | PARTIAL | Cross-source joins and reconciliation proven with live source data, schema drift and failure/replay tests. |
| 07 | Database Engineering | PostgreSQL warehouse and ArcaP business DB, Dremio, warehouse DDL/security scripts | PARTIAL | Migration, least-privilege roles, performance, connection-pool, backup and restore tests. |
| 08 | Data Warehouse | PostgreSQL warehouse, dbt marts and Dremio | PARTIAL | Complete dimensional build, workload test, access review and restore evidence. |
| 09 | Data Lake / Lakehouse | MinIO, Dremio, Polaris and Iceberg-related services/configuration | PARTIAL | Real object-store source, Iceberg table lifecycle, catalog integration, partitioning and read/write verification. |
| 10 | Data Modeling | DBML, schema YAML, domain models, dbt dimensions/facts | PARTIAL | Reviewed business definitions, conformed dimensions, model contracts and customer-approved semantic definitions. |
| 11 | Master Data Management | Phase-3 PostgreSQL/MinIO customer comparison models | PARTIAL | Golden-record creation, matching rules, survivorship, merge/unmerge, stewardship and audit tests. Comparison reports alone are not MDM. |
| 12 | Data Quality | YAML rules, Spark quality runner, dbt tests and quality dashboards | PARTIAL | Execute all rules on representative fixtures; verify quarantine, severity thresholds, owner alerts and quality score history. |
| 13 | Data Governance | Domain ownership/classification metadata, governance validation and security documentation | PARTIAL | Named dataset owners/stewards, approval workflows, retention/deletion enforcement and periodic access review evidence. |
| 14 | Metadata Catalog | DataHub services and ingestion/catalog scripts; OpenMetadata service definitions | PARTIAL | Successful metadata ingestion, search, glossary, ownership, classification and lifecycle verification. |
| 15 | Data Lineage | OpenLineage provider, dbt artifacts and DataHub governance sync DAG | PARTIAL | End-to-end lineage emitted from a real run and verified across source → transform → serving dataset. |
| 16 | Data Security & Privacy | Keycloak, JWT authorization, RBAC, warehouse security SQL, secrets template and security policy | PARTIAL | Threat review, secret rotation, TLS/encryption, PII masking, tenant isolation, audit and privacy acceptance evidence. |
| 17 | Data Migration | Database import/export scripts and warehouse/Fabric ingestion utilities | PARTIAL | A versioned migration plan with dry-run, row-count reconciliation, rollback and customer sign-off. No complete migration workflow is evidenced. |
| 18 | Workflow Orchestration | Apache Airflow DAGs, scheduler and manual Airbyte sync DAG | PARTIAL | Successful scheduled run, retries, backfill, concurrency, SLA alert and recovery tests. |
| 19 | Data Observability | Prometheus, Grafana, Loki, Tempo, OpenTelemetry and alert configuration | PARTIAL | Verify real targets, trace/log correlation, freshness/volume metrics, actionable alerts and incident runbooks. |
| 20 | Real-time Streaming | Kafka and Schema Registry service definitions | PARTIAL | Producer/consumer execution, schema compatibility, offsets, replay, lag, dead-letter and recovery tests. |
| 21 | BI Data Preparation | dbt marts, Superset bootstrap/query scripts and dashboard definitions | PARTIAL | Published trusted datasets, semantic definitions, dashboard validation, row-level security and business UAT. |
| 22 | Data APIs | Authenticated portal API and SSO gateway integration | PARTIAL | Approved data-product endpoints, schema/version contracts, rate limits, tenant isolation and consumer acceptance. |
| 23 | Backup & Recovery | No complete, verified backup/restore workflow found | NOT EVIDENCED | Encrypted/versioned backup automation and a successful isolated restore with measured RPO/RTO. |
| 24 | Managed Data Services | Monitoring and operations scaffolding exists | PARTIAL | Service catalogue, support/SLA process, on-call ownership, incident handling, change management and monthly service reporting. |
| 25 | Custom Data Products | dbt marts, APIs and BI outputs provide building blocks | PARTIAL | A scoped customer-specific product with ownership, quality SLO, access contract, documentation and acceptance sign-off. |

## 2. Twelve functional responsibility areas

| # | Blueprint responsibility area | Repository mapping | Assessment / gap |
|---:|---|---|---|
| 01 | Data Strategy & Architecture | Architecture docs, integration audit, Terraform and deployment topology | PARTIAL — architecture exists; approved target, ADRs, customer-specific sizing and risk/cost decisions remain. |
| 02 | Data Ingestion & Integration | Source configs, connector registry, Airflow, Airbyte API DAG, dbt sources | PARTIAL — no live end-to-end source sync/reconciliation evidence yet. |
| 03 | Data Processing & Transformation | dbt, Spark helpers, pipelines, cleaning and normalization code | PARTIAL — both target adapters and data correctness still require runtime proof. |
| 04 | Database & Storage | PostgreSQL, MinIO, Dremio, Polaris and Elasticsearch services | PARTIAL — storage/source registration, access and restore are not fully verified. |
| 05 | Data Modeling & Warehousing | DBML, schema domains, dbt models, PostgreSQL warehouse and Dremio | PARTIAL — model builds, business semantics and warehouse acceptance remain. |
| 06 | Data Quality & Observability | YAML quality rules, dbt tests, Prometheus/Grafana/OTel | PARTIAL — test execution and live alert evidence remain. |
| 07 | Data Governance & Stewardship | Domain metadata, classification, governance scripts and policies | PARTIAL — operational owner/steward workflows and enforcement remain. |
| 08 | Metadata & Data Lineage | DataHub, OpenMetadata service, OpenLineage and dbt artifacts | PARTIAL — real lineage/catalog ingestion must be run and inspected. |
| 09 | Master & Reference Data | Phase-3 customer comparison models | PARTIAL — no golden-record and survivorship workflow. |
| 10 | Data Security & Privacy | Keycloak, JWT, RBAC, warehouse grants, secret templates | PARTIAL — security scans, rotation, masking, isolation and privacy review remain. |
| 11 | Analytics & Data Products | dbt marts, Superset, portal API | PARTIAL — customer-facing product acceptance and semantic contracts remain. |
| 12 | Data Platform Operations | Compose, Kubernetes, Terraform, GitHub Actions, observability | PARTIAL — CI has source/config checks; runtime deployment, rollback, backup and cost controls remain. |

## 3. End-to-end architecture crosswalk

| Blueprint stage | Unified platform implementation | Remaining gate |
|---|---|---|
| Sources | PostgreSQL, external APIs/files, RSS/sitemap and planned Airbyte-managed connectors | Authorized source inventory, owner/classification and credentials. |
| Ingestion | Airflow, connector framework and Airbyte API-triggered DAG | Real sync, retries, idempotency, checkpointing and reconciliation. |
| Raw / Bronze | MinIO, raw payload storage and dbt bronze models | Real object-store landing, partition/retention and source immutability checks. |
| Processing / Validation | Python/Spark, schema validators, dbt staging and data-quality rules | Execute invalid-record quarantine and data contract tests. |
| Curated / Silver | dbt silver models and PostgreSQL schemas | Full model build and referential/data-quality proof. |
| Warehouse / Lakehouse | PostgreSQL warehouse, Dremio, Polaris/Iceberg configuration | Register real sources, build tables, verify query performance and catalog. |
| Gold / Data Products | dbt marts, Superset datasets and authenticated portal API | Semantic definitions, access policies, business UAT and product SLAs. |
| Consumers | BI, portal/API, analysts and downstream applications | Consumer contract, tenant boundary and acceptance evidence. |

Cross-cutting controls must apply across every stage: identity/access, data quality/observability, metadata/lineage, governance/privacy/retention, cost/capacity, audit and incident response.

## 4. Reliability, governance and security requirements

The blueprint's reliability requirements are acceptance tests, not just design notes:

- Retry with bounded exponential backoff.
- Idempotency and stable keys; reruns must not create unintended duplicates.
- Deduplication and schema-evolution/drift handling.
- Quarantine invalid records with an owner decision and correction/reprocessing evidence.
- Backfill/replay and late-arriving data handling.
- Source-to-target row-count and business reconciliation.

Governance must record Business Owner, Technical Owner and Data Steward for each critical dataset; classification must use Public, Internal, Confidential or Restricted; access approval, retention, deletion, residency, portability and vendor exit must be documented. AI use of customer data requires explicit authorization and legal/contract review.

Security acceptance includes MFA, individual identities, RBAC/ABAC and least privilege, encryption in transit/at rest, secret rotation/revocation, sensitive-data discovery/masking, tamper-resistant audit evidence, secure CI/CD, dependency scanning and separate encrypted backup access. Framework references do not themselves establish certification or legal compliance.

## 5. Customer lifecycle and approval gates

The repository currently has engineering workflows and technical documentation, but the complete customer delivery lifecycle is not evidenced as an operational workflow. Before customer production use, add/verify:

1. Lead qualification and scope.
2. NDA/contract, data rights and lawful purpose.
3. Discovery and measurable success criteria.
4. Source/data assessment.
5. Architecture and cost estimate.
6. Explicit approval gate.
7. Development and review.
8. Testing, quality, security and reconciliation.
9. Customer UAT.
10. Production release with rollback and monitoring.
11. Handover, training and runbooks.
12. Support, SLA and change management.

Required gates: G1 Business, G2 Data, G3 Architecture, G4 Security, G5 Development, G6 Quality, G7 Release and G8 Customer. Evidence and approver must be recorded for every gate.

## 6. Ten acceptance criteria for the first foundation

| # | Acceptance criterion | Current evidence | Status |
|---:|---|---|---|
| 1 | Connect one real source securely | Source definitions and manual Airbyte/Dremio integration contracts | NOT PROVEN — runtime credentials/source must be configured and tested. |
| 2 | Ingest data repeatably | Airflow and connector code; manual Airbyte DAG | PARTIAL — real sync and rerun test pending. |
| 3 | Clean and transform data | dbt models and cleaning utilities | PARTIAL — run against known fixtures and reconcile. |
| 4 | Detect invalid records | YAML quality rules, schema validation and dbt tests | PARTIAL — execute and verify quarantine/alerts. |
| 5 | Store data reliably | PostgreSQL and MinIO Compose services | PARTIAL — health, persistence, permissions and restore pending. |
| 6 | Prevent unauthorized access | Keycloak, JWT, RBAC and warehouse grants | PARTIAL — negative authorization tests and full review pending. |
| 7 | Prevent unintended duplicates on rerun | Upsert/checksum patterns and connector code | PARTIAL — idempotency/replay test evidence pending. |
| 8 | Detect failures and recover | Airflow retries and observability configuration | PARTIAL — fault injection and recovery drill pending. |
| 9 | Restore from backup and demonstrate result | No verified restore workflow found | NOT EVIDENCED. |
| 10 | Provide customer delivery evidence and documentation | Documentation and integration reports | PARTIAL — customer UAT, handover and sign-off package pending. |

## 7. Repository structure crosswalk

The blueprint's recommended structure is a logical capability map, not a mandatory directory-renaming instruction. Existing repository layout is retained; avoid a large disruptive restructure during this integration.

| Blueprint area | Existing repository location |
|---|---|
| docs / architecture | `docs/`, `docs/integration/`, `architecture/` |
| config | `config/`, `schema/`, `.env.template` |
| ingestion | `src/ingestion/`, `shared/job_connectors/`, `pipelines/`, `dags/` |
| storage | `postgres/`, MinIO service, `dbt/models/bronze/` |
| transformations / modeling | `dbt/`, `pipelines/`, `schema/models/` |
| governance / metadata / lineage | `schema/domains/`, `scripts/catalog/`, DataHub and OpenMetadata service configuration |
| quality | `scripts/quality/`, `tests/data_quality/`, dbt tests |
| security | Keycloak, `scripts/warehouse/`, `SECURITY.md`, Kubernetes RBAC |
| orchestration | `dags/`, Airflow and Airbyte integration |
| analytics / APIs | dbt marts, `scripts/superset/`, `ops/portal-api/`, `frontend/` |
| platform / tests / CI | `docker-compose.yml`, `k8s/`, `terraform/`, `tests/`, `.github/workflows/` |

## 8. Remaining A–Z business and operating model

The blueprint also requires a practical operating model beyond code:

- Select one initial customer segment and one or two services; do not launch every service at once.
- Maintain a service catalogue, proposal/scope/contract templates and customer delivery pack.
- Price by source count, volume, complexity, security, infrastructure, engineering effort, testing and support; do not invent a fixed price without scope.
- Assign founder/owner approval, technical owner, data steward, operator and consumer responsibilities.
- Hire specialist engineering, database/cloud, security/privacy, QA and business-analysis roles only when workload and revenue justify them.
- Track business KPIs (revenue, margin, acquisition, retention, proposal conversion, recurring revenue, satisfaction), technical KPIs (pipeline success, freshness, quality, throughput, latency, failures, MTTD/MTTR, availability, cost) and governance/security KPIs (ownership/classification, access reviews, retention, open findings, incident response and lineage coverage).

This repository integration is a technical foundation, not proof that the company operating model, customer contracts, pricing, staffing, legal review or managed-service obligations are complete.

## 9. Final audit rule

No module or service is PASS based solely on file presence, README text, Compose service declaration or a successful syntax check. PASS requires:
1. requirements, interface and schema documented;
2. source/config references resolve;
3. dependencies and security review pass;
4. unit/integration/data tests pass;
5. runtime health and data correctness are demonstrated;
6. rollback/operations and owner/acceptance evidence exist.

The hosted CI workflow currently validates source syntax/configuration, Compose model parsing and dbt dependency/parse checks. It does not prove live Dremio/PostgreSQL/MinIO/Elasticsearch data flows, Kubernetes deployment, backup/restore, customer acceptance or production security.
