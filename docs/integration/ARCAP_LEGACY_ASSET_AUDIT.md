# ArcaP unique asset audit and integration decisions

**Source repository:** `loginsa2004/ArcaP`, audited at main commit
`61ae0c5491d6c74affea208b2f8c8ac4be9cd50e`.  
**Target:** `loginsa2004/FreshDataPlatform`, integration branch only.  
**Rule:** No ArcaP main changes. NILA and COLOSSUS Engine are out of scope.

## 1. Repository inventory

A recursive Git tree comparison at the initial audit checkpoint found 698 ArcaP
files whose paths were not present in the FreshDataPlatform tree at that time.
The largest unique groups were:

| Area | Unique files | Decision |
|---|---:|---|
| Documentation | 407 | Preserve as source reference; selectively rewrite unified runbooks instead of copying duplicate/localized docs wholesale. |
| Scripts | 148 | Audit and select only safe, maintained, non-duplicated functionality. Do not bulk-import. |
| Assets/images | 43 | Brand and presentation assets are not runtime Data Engineering dependencies. |
| AI/RAG services | 29 | Excluded pending security, dependency and binary-license review. |
| Kubernetes manifests | 8 | AI-specific manifests depend on the excluded AI service family. |
| MinIO sample data | 5 | Imported into `minio/sample-data/` and seeded into the unified Bronze bucket. |
| Docker Compose variants | 7 | Excluded in favor of one unified Compose graph. |
| PostgreSQL initializers | 3 | Historical versions excluded; a reconciled, secret-free development initializer was written. |
| Dremio files | 2 | Dremio configuration content and setup guidance are represented in the unified config/docs. |
| OpenMetadata files | 2 | Existing unified service stack and setup documentation take precedence over legacy quickstart defaults. |

Counts are a historical path-level inventory, not a claim that every file is
production code. Many unique paths are generated reports, localized copies,
screenshots, duplicate setup attempts or one-off diagnostics.

## 2. Integrated source assets

- The 20 ArcaP SQL models, six model/source YAML files and five Phase-3 dbt
  singular tests are integrated into the unified dbt tree.
- Dremio OSS 26.0.5 configuration and the Dremio demonstration setup SQL are
  represented in the unified Compose/configuration.
- The MinIO sample datasets `customers_external.csv`,
  `products_catalog.csv`, `inventory_detailed.csv`,
  `transactions_2025.csv` and `analytics_summary.json` are now stored under
  `minio/sample-data/`. The Compose bucket initializer copies them to
  `s3://bronze/arcap_sample/`.
- ArcaP business/Phase-3 data shapes are recreated in
  `postgres/init-unified/01-business-demo.sql` with synthetic development
  fixtures and no hardcoded database credentials.
- Dremio source registration and physical MinIO setup are documented in
  `docs/integration/DREMIO_SOURCE_SETUP.md`.
- Airbyte's supported integration is an on-demand Airflow DAG using the
  self-managed public API, not the legacy ArcaP API-v1 Compose overlays.

## 3. Security findings — do not import or execute these legacy scripts

The following findings were observed directly in the ArcaP main source tree.
The integration branch does not copy these scripts.

### Hard-coded credentials and tokens

- `scripts/setup-dremio.py` contains hard-coded Dremio admin credentials and
  a hard-coded new-user password.
- `scripts/setup_dremio_complete.py` contains hard-coded Dremio, PostgreSQL
  and MinIO credentials.
- `scripts/create_all_sources_v3.py`, `scripts/create_minio_source.py`,
  `scripts/create_elasticsearch_source.py` and
  `scripts/create_es_vds_dremio26.py` contain hard-coded Dremio admin
  credentials; source scripts also contain static database/object-store
  credentials.
- `scripts/setup_airbyte_integration.py` uses the legacy
  `http://localhost:8001/api/v1` endpoint and static PostgreSQL/MinIO
  credentials.
- `scripts/auto-sync-dremio-openmetadata.py` embeds a static OpenMetadata JWT
  token in source code. Treat that token as exposed because it is committed
  to the repository. Revoke/rotate it in the issuing OpenMetadata deployment
  if it is still valid, and replace any deployed use with a least-privilege
  secret reference. The token value is intentionally not reproduced here.

### Destructive operations

- `scripts/drop_tables.py` deletes Dremio catalog objects.
- `scripts/drop_tables_sql.py` issues `DROP TABLE IF EXISTS` statements.
- `scripts/clean_pg.py` runs `TRUNCATE TABLE customers CASCADE`.
- `scripts/reset_demo_data.sql` truncates customer data and drops the
  simulation table before reseeding.

These are not safe defaults for a unified platform and were not imported.
The unified cleanup utility was instead hardened to require explicit opt-in
and an explicit MinIO bucket allow-list.

### Duplicated and stale orchestration

ArcaP contains many variants of Dremio source/VDS setup, metadata refresh,
MinIO source creation, Elasticsearch VDS creation and debug scripts. Several
use different API versions, hard-coded localhost assumptions and different
source names. Importing all variants would create conflicting ways to mutate
the same Dremio catalog. The unified branch documents one source contract and
keeps source creation as an explicit administrator step.

## 4. Legacy deployment files intentionally excluded

The following Compose files are not part of the unified runtime:

- `docker/docker-compose.yml`
- `docker-compose-minimal.yml`
- `docker-compose-ai.yml`
- `docker-compose-airbyte.yml`
- `docker-compose-airbyte-stable.yml`
- `docker-compose-openmetadata-official.yml`
- `docker-compose-openmetadata-standalone.yml`
- `docker-compose-superset.yml`

Reasons include duplicated PostgreSQL/MinIO/Dremio/OpenMetadata stacks,
hard-coded default credentials, mutable image tags, stale external Docker
network references, service/version drift and incompatible ports. The
unified Compose stack reuses FreshDataPlatform's existing MinIO, Airflow,
PostgreSQL, DataHub, Superset and observability services and adds the reviewed
ArcaP Dremio, Polaris, business PostgreSQL and OpenMetadata components.

The ArcaP `requirements.txt` and `setup.py` were not copied as a second
package manifest. The unified `pyproject.toml` is the dependency source of
truth; the Dremio extra is aligned to the dbt 1.11 adapter line.

## 5. AI/RAG family — deferred, not silently discarded

The 29 unique AI service files include RAG API, embedding service, chat UI,
OOC guard source and a bundled wheel. The initial security inspection found:
- permissive/wildcard CORS configuration;
- default or static credentials in service configuration;
- an optional guard path that can fail open;
- a bundled OOC guard wheel whose provenance/license and reproducible build
  are not established by the repository evidence.

These services and their `k8s/ai` manifests are therefore not copied or wired
into the unified Data Engineering Compose stack. Before reconsideration,
perform a complete license/SBOM review, remove default credentials, enforce
CORS allow-lists, fail closed when policy enforcement is enabled, bound
uploads/requests, define tenant/data boundaries, pin images and model
artifacts, and add security/integration tests. This is separate from the
COLOSSUS Engine and must not touch NILA or COLOSSUS.

## 6. PostgreSQL initializer decision

ArcaP's historical `postgres/init/01-create-base-tables.sql` and
`postgres/init/02-enrich-business-data.sql` were not mounted as-is. One
contains hard-coded database credentials; the enrichment script assumes a
different schema from the base initializer. The unified replacement is
`postgres/init-unified/01-business-demo.sql`, which has synthetic fixtures,
idempotent inserts and no embedded passwords. CI runs it twice against
PostgreSQL 16 and checks row counts and referential integrity.

The initializer runs only when the PostgreSQL data volume is first created.
Existing volumes require a deliberate migration; do not delete persistent
volumes to force initialization.

## 7. Integration policy

The goal is a coherent platform, not a copy of every historical experiment.
A source asset is imported only when it:
1. maps to a required Data Engineering capability or useful sample dataset;
2. has a clear owner and canonical location;
3. uses supported service/API versions;
4. contains no embedded secrets or unsafe destructive defaults;
5. has dependencies and license provenance reviewed;
6. can be tested and documented in the unified runtime.

The exact DE-001 through DE-025 coverage is recorded in
`25_DE_MODULE_VERIFICATION.md`; the full A–Z service and responsibility
crosswalk is in `DATA_ENGINEERING_AZ_BLUEPRINT_CROSSWALK.md`.

No ArcaP main files, FreshDataPlatform main files, NILA files or COLOSSUS
Engine files were modified by this audit.


## 8. MinIO image availability resolution

The old `minio/minio` and `minio/mc` public images were removed from their
former publishing channels, and integration CI confirmed the old server image
could no longer be pulled. The unified Compose and Kubernetes manifests now
use Chainguard's public `cgr.dev/chainguard/minio:latest` and
`cgr.dev/chainguard/minio-client:latest` images, preserving the MinIO API and
Console needed by the existing SSO bridge. Chainguard rebuilds these images
frequently and publishes SBOM/provenance. The free tier exposes `latest` and
`latest-dev` tags; Compose/Kubernetes are configured to refresh the images.
Production promotion should record and approve image digests. The image SBOM
includes AGPL-3.0, so MinIO license obligations still require review.


### Maintained MinIO image pin

- Server: `cgr.dev/chainguard/minio@sha256:9e0fad30710a7b9d362aeb2f730cf6b431906dd1a67ed8f21b092af81f3f1513`
- Client: `cgr.dev/chainguard/minio-client@sha256:83dc28c5f83874025e4343d33d228ed0a2f0c45346f6b0168bffb6ed35d68e67`

These digests were obtained from the successful public-image pull in GitHub Actions.
CI now compares the current public `latest` digests against the reviewed pins
and fails if they move, requiring an explicit SBOM/provenance review and pin
update rather than silently accepting a new image.
