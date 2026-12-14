# Unified Data Engineering Integration Audit

Status: IN PROGRESS — NOT MERGED

Target integration branch: `integration/unified-data-engineering`
Source repositories:
- `loginsa2004/FreshDataPlatform` (base platform)
- `loginsa2004/ArcaP` (capability source)

## Guardrails
- Do not modify either source repository's `main` branch.
- Do not rename the 19 shared-path files.
- Do not overwrite a shared file by choosing the smaller file.
- Preserve both upstream license/copyright notices and source attribution.
- No final merge until all 19 shared-path items have a reviewed resolution and pass their applicable validation.
- Keep the Data Engineering integration separate from NILA source changes.

## Tree inventory
- FreshDataPlatform: 606 tracked blobs; tree `b1b33ae6756b31533cc73be8c413c6b605be6686`.
- ArcaP: 750 tracked blobs; tree `61ae0c5491d6c74affea208b2f8c8ac4be9cd50e`.
- Shared relative paths: 19.
- Byte-identical shared files: 0.
- Shared paths with different content: 19.

## Shared-path resolution register

| Path | Current finding | Required resolution | Status |
|---|---|---|---|
| `.github/CODEOWNERS` | Different owners and path coverage | Consolidate ownership only after confirming maintainers and directory ownership | REVIEW |
| `.github/ISSUE_TEMPLATE/bug_report.md` | Different fields and diagnostic detail | One template retaining both projects' useful diagnostics | REVIEW |
| `.github/ISSUE_TEMPLATE/feature_request.md` | Different proposal fields | One common template retaining impact, alternatives and acceptance criteria | REVIEW |
| `.github/PULL_REQUEST_TEMPLATE.md` | Different checklists | One template covering tests, risk, rollback, security and observability | REVIEW |
| `.gitignore` | Both contain distinct generated paths and secret exclusions | Union rules; verify negations and no generated/source data accidentally hidden | REVIEW |
| `CONTRIBUTING.md` | Fresh requires DCO and license triage; ArcaP has additional contribution workflow | Consolidate contribution process without dropping DCO or upstream license obligations | REVIEW |
| `LICENSE` | MIT texts identify different copyright holders (2026 Karel Goense; 2025 Mustapha Fonsau) | Preserve both notices and MIT terms; legal attribution review before final form | BLOCKED-LEGAL-REVIEW |
| `Makefile` | Different command sets; ArcaP contains destructive `clean` behavior and demo credential echoes | Build one command interface; remove unsafe credential echoes and guard destructive operations | REVIEW |
| `README.md` | Different product descriptions, services and claims | Write one evidence-backed platform README; do not retain unverified production-ready claims | REVIEW |
| `SECURITY.md` | Fresh has detailed runtime secret controls; ArcaP has private vulnerability reporting and default-credential warnings | One policy retaining both sets of security requirements and verified contact route | REVIEW |
| `dbt/README.md` | Different adapter assumptions (Postgres/Fresh vs Dremio/ArcaP) | Document the unified multi-target execution model after adapter validation | REVIEW |
| `dbt/dbt_project.yml` | Different project names/profiles and model layouts | One dbt project only after proving model compatibility and target-specific configuration | BLOCKED-ARCHITECTURE |
| `dbt/macros/generate_schema_name.sql` | Logic is functionally equivalent; Fresh includes explanatory comments | Keep one macro with tested schema behavior for both target adapters | REVIEW |
| `dbt/package-lock.yml` | Lock entries differ; Fresh locks dbt_utils 1.3.3, ArcaP 1.3.0 | Regenerate from the final packages manifest using dbt; never hand-edit the generated hash | BLOCKED-REGENERATION |
| `dbt/packages.yml` | Same dependency, different versions (1.3.3 vs 1.3.0) | Resolve compatible version against both model sets, then keep one manifest | REVIEW |
| `docker-compose.yml` | Different service stacks; ArcaP file includes hardcoded credentials and overlaps Airflow/Postgres/MinIO services | Compose one service graph, reconcile ports/networks/volumes/healthchecks, move secrets to environment/secret sources | BLOCKED-SECURITY-AND-TOPOLOGY |
| `k8s/README.md` | Different deployment scope and instructions | One deployment guide based on actual retained manifests and validated commands | REVIEW |
| `pyproject.toml` | Python floor differs (Fresh >=3.9, ArcaP >=3.11); dependency and entry-point sets differ | Inspect source compatibility and combine extras/tooling without dropping either runtime | BLOCKED-COMPATIBILITY |
| `scripts/README.md` | Different script inventories and usage | Consolidate after script inventory, path and command validation | REVIEW |

## Verified technical blockers discovered so far

1. Python compatibility is not a simple union: FreshDataPlatform declares Python >=3.9, while ArcaP declares >=3.11. Raising the floor without source compatibility checks could break Fresh modules.
2. The dbt projects use different profiles/adapters: FreshDataPlatform declares `dbt-postgres`; ArcaP declares `dbt-dremio`. A single dbt project can select one target per invocation, but adapter-specific SQL and model configs must be tested before claiming one unified project works.
3. The dbt package manifests both request `dbt-labs/dbt_utils`, but versions differ (1.3.3 and 1.3.0). The final lock must be regenerated with dbt.
4. ArcaP's Compose file contains hardcoded development credentials, including database/object-store credentials and an Airflow Fernet key. These must not be carried into the unified deployment.
5. The two MIT license files contain different copyright notices. Both must remain represented; do not replace one with the other.

## Validation gates (all required before a shared file is marked PASS)

- YAML/TOML syntax validation.
- Reference/path/import checks for every changed configuration.
- Python dependency resolution and supported-version checks.
- dbt parse/deps/compile for each intended target; dbt tests where runtime services are available.
- Docker Compose config validation; service name, port, network, volume and dependency conflict checks.
- Secret scan and credential placeholder verification.
- Documentation links and command checks.
- CI results recorded with commit SHA.

## Current completion rule

A path is not PASS merely because a combined file was written. It becomes PASS only after its references and applicable validation gates succeed. The final merge remains blocked until all 19 paths are PASS or have an explicitly documented, user-approved exception.
