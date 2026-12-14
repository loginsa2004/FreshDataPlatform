# Airbyte integration contract

## Decision

Airbyte is an external ingestion runtime, not a service in the main Compose project.
The two historical ArcaP overlays (`docker-compose-airbyte.yml` and
`docker-compose-airbyte-stable.yml`) are intentionally not copied into the
unified stack. They use obsolete service images/environment contracts, static
development credentials, a hard-coded external Docker network, and an
incorrectly shared PostgreSQL dependency.

The current Airbyte OSS deployment path is `abctl`, which provisions a
dedicated kind Kubernetes cluster inside Docker and installs Airbyte with Helm.
It does not attach Airbyte to an existing Compose network. Do not add
`container_name`, network aliases, or guessed service DNS entries to bridge
that boundary. See the official [abctl deployment guide](https://docs.airbyte.com/platform/deploying-airbyte/abctl)
and [OSS quickstart](https://docs.airbyte.com/platform/using-airbyte/getting-started/oss-quickstart).

## Supported local deployment path

Prerequisites from Airbyte's current quickstart: Docker running, and a host
with at least 4 CPUs and 8 GB RAM recommended (2 CPUs / 8 GB can use
`--low-resource-mode`). Airbyte's install may take up to 30 minutes.

Linux/macOS:

```bash
curl -LsfS https://get.airbyte.com | bash -
abctl version
abctl local install
abctl local status
abctl local credentials
```

Windows host:
1. Install and start Docker Desktop.
2. Download the Windows `abctl` release from the official
   [abctl releases](https://github.com/airbytehq/abctl/releases) page and add
   the extracted executable to PATH.
3. In a new PowerShell window, run:

```powershell
abctl version
abctl local install
abctl local status
abctl local credentials
```

Do not run Airbyte's Kubernetes-in-Docker deployment inside Android Termux.
Use the Docker-capable Windows/Linux host for Airbyte; Termux is only a later
local validation shell for the repository checks that are compatible with it.

For a constrained machine, use `abctl local install --low-resource-mode`.
The Connector Builder is unavailable in low-resource mode. The deployment
credentials are generated; retrieve them with `abctl local credentials`.
Never commit the output.

## Integration boundary with this platform

1. Run Airbyte on a Docker-capable host with the required resources. It is not
   expected to run inside Termux on an Android handset.
2. Expose the Airbyte UI/API only on a trusted private network or behind HTTPS
   ingress. Do not publish an unauthenticated API to the public internet.
3. Create an Airbyte application/service identity in the UI and store its
   client ID and secret in the platform's secret manager or local untracked
   environment. Do not store either value in Git.
4. Configure Airflow with an explicit reachable `AIRBYTE_BASE_URL` and
   `AIRBYTE_CLIENT_ID` / `AIRBYTE_CLIENT_SECRET`. From inside an Airflow
   container, `localhost` means the Airflow container itself; use a reachable
   host/ingress URL instead.
5. Use Airbyte's supported public API, not the deprecated internal
   Configuration API. For self-managed Airbyte the API base path is
   `/api/public/v1/`; obtain a short-lived bearer token from
   `/api/public/v1/applications/token` and refresh it as required.
6. Create sources, destinations, and connections only after their network
   routes, TLS, credentials, workspace permissions, and data destinations
   have been verified. No connection IDs or production credentials are
   assumed by this repository.
7. Trigger syncs from Airflow only after a real connection has been created
   and a test sync has succeeded. Run dbt only after the ingestion job reports
   success and freshness/reconciliation checks pass.

Official API references:
- [API access and token creation](https://docs.airbyte.com/platform/using-airbyte/configuring-api-access)
- [API documentation and self-managed base paths](https://docs.airbyte.com/developers/api-documentation)

## Validation and hand-off

The Airbyte integration is source/configuration prepared, not runtime complete,
until all of the following evidence is recorded:

- `abctl local status` shows healthy deployments;
- Airbyte API authentication and workspace listing succeed from the Airflow
  network namespace;
- at least one PostgreSQL-to-MinIO (or approved target) test connection sync
  succeeds;
- row counts / checkpoints / freshness are reconciled;
- Airflow can trigger and observe that connection without exposing secrets;
- the resulting data is visible to Dremio and the intended dbt models compile
  and run against it.

The legacy ArcaP overlays remain in the source repository for provenance only;
they are not executable integration assets for this unified platform.
