# Security Policy — Unified Data Engineering Platform

This policy consolidates the security controls and reporting guidance from
FreshDataPlatform and ArcaP. Component-specific controls remain applicable.

## Reporting a vulnerability

**Do not report security vulnerabilities in public GitHub issues.**

Use GitHub's private vulnerability reporting feature where enabled, or contact
the ArcaP security maintainer privately at mfonsau@talentys.eu with subject
`[SECURITY] Unified Data Engineering Platform — <brief description>`.
Include a description, reproduction steps or proof of concept, affected
components/versions, impact assessment, and suggested mitigation if available.
Do not include real customer data or live credentials in the report.

The ArcaP policy targets acknowledgement within 48 hours, initial assessment
within 5 business days, and remediation targets of 30 days for critical and
90 days for other issues. These are targets, not guaranteed service levels.

## Supported versions

Until a unified release policy is formally established, support status must be
declared per released component/version. Do not infer that historical ArcaP
version support guarantees support for the unified platform.

## Secrets and credentials

- Never commit populated `.env` files, passwords, API keys, tokens, private
  keys, cloud credentials, or database credentials.
- Use untracked local environment files, deployment secrets, or an approved
  secret manager. Commit only sanitized templates with placeholder values.
- Required runtime secrets must be strong, non-placeholder values. In
  particular, configure `MINIO_SSO_BRIDGE_SESSION_SECRET` (32+ characters)
  and `KEYCLOAK_GATEWAY_CLIENT_SECRET` before enabling the corresponding
  integrations.
- Keep demo auto-login and demo-admin features disabled outside isolated demo
  environments. Never treat usernames or demo credentials as secret storage.
- Rotate any credential that may have been exposed.

## Service hardening

- Change all vendor/sample default credentials before exposing services.
- Restrict administrative interfaces and databases to trusted networks.
- Enable TLS for externally reachable endpoints.
- Apply least-privilege access, authentication, authorization, and network
  segmentation.
- Protect backups, object storage, metadata catalogs, vector stores, and logs.
- Review CORS, API authentication, tenant isolation, and data export controls
  before production deployment.
- Keep dependencies and container images patched; scan images and dependencies.

## Runtime and third-party components

The platform may include components with different licenses and security
lifecycles. Review upstream security advisories and license terms when adding
or upgrading dependencies and images. Record material changes in the relevant
third-party notices and dependency manifests.

## Security verification

Run the available secret scans, dependency/image scans, configuration checks,
and relevant security tests before release. A clean source scan does not prove
that a deployed environment is secure; verify runtime configuration separately.

## Related guidance

See `CREDENTIALS_STANDARDS.md`, `THIRD_PARTY_LICENSES.md`, and the deployment
security documentation where present.
