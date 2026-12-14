# Termux validation handoff — do not merge from this checklist

This handoff is prepared for the final local validation phase. It is not an
instruction to begin Termux work while integration preparation is still open.

## Entry gate

Start the Termux phase only after the integration branch has:
- all planned source/config/documentation integration committed;
- the latest Unified Integration CI run green;
- no unresolved source-code or static validation failures;
- all non-Termux runtime checks clearly identified and assigned to a
  Docker-capable Windows/Linux host.

The source main branches must remain unchanged. Do not create a PR or merge
until the final evidence is reviewed.

## Termux-compatible validation

Termux is suitable for Git, Python syntax/configuration checks and the local
validator. It is not the Docker host for this stack; Android/Termux should not
be used to run the full Compose/Dremio/Airbyte deployment.

~~~bash
pkg update -y
pkg install -y git python make

cd ~
if [ -d FreshDataPlatform/.git ]; then
  cd FreshDataPlatform
  git fetch origin
  git checkout integration/unified-data-engineering
  git pull --ff-only origin integration/unified-data-engineering
else
  git clone --branch integration/unified-data-engineering \
    https://github.com/loginsa2004/FreshDataPlatform.git
  cd FreshDataPlatform
fi

python -m pip install --upgrade pip
python -m pip install PyYAML pytest

git status --short
git branch --show-current
python -m pytest -q tests/unit/test_integration_safety_gates.py
bash scripts/validate-unified-integration.sh
~~~

Expected branch: integration/unified-data-engineering. Do not continue if
Git reports another branch or uncommitted changes that were not intentionally
made.

## Docker-capable host validation (not Termux)

Run these on the Windows/Linux machine that owns Docker Desktop/Engine:

1. Copy .env.template to an untracked .env and replace every
   REPLACE_WITH_... value with unique secrets.
2. Keep PLATFORM_BIND_ADDRESS=127.0.0.1 (secure default); set it to 0.0.0.0 only when intentional LAN access is required and the host firewall is configured. Review docker compose --env-file .env config.
3. Start services in dependency-aware groups and inspect docker compose ps
   and health/log output.
4. Register Dremio sources exactly as described in
   DREMIO_SOURCE_SETUP.md; verify PostgreSQL and Elasticsearch relations.
5. Run PostgreSQL dbt build/tests, then Dremio dbt parse/compile/build/tests
   separately.
6. Install Airbyte separately with abctl on the Docker host; configure an
   application and real connection; run the manual Airflow DAG and reconcile
   source/target counts.
7. Verify MinIO object-store ingestion, Elasticsearch indices, catalog/lineage,
   observability and security controls.

Do not delete existing PostgreSQL, MinIO, Dremio, Elasticsearch or other
persistent volumes to force a clean start. Inspect and back up first. The new
ArcaP PostgreSQL init script only runs on a fresh data volume; existing
installations require a reviewed migration.

## Evidence to retain

Record the tested commit SHA, command, tool version, exit code, test summary,
service health, row counts and any remaining WAIT items. Attach sanitized
logs only; never paste passwords, tokens, private keys, connection strings
with credentials, customer data or .env contents.

## Merge gate

Merge remains blocked until:
- Termux-compatible checks pass;
- Docker Compose and service health checks pass on the Docker host;
- PostgreSQL and Dremio dbt workflows pass against configured sources;
- one real Airbyte sync succeeds and is reconciled;
- security, lineage, quality, backup/restore and release rollback evidence is
  reviewed;
- every remaining exception is documented and explicitly approved.

This handoff intentionally does not contain a merge command.


## Current pre-Termux CI checkpoint

The six-job integration workflow passed on code commit
`9c63e3daaf0ce6acff86e439c18d2ca047ccbc73`.
[Open the successful run](https://github.com/loginsa2004/FreshDataPlatform/actions/runs/49189479229).

The current branch head is `b7bde0cd5db0484b1d2a43c19f51be1689c48d5a`;
the commits after the CI-tested code commit update audit/handoff documentation
only. If any source/configuration code changes before the local run, CI must
be rerun on the new code commit.
