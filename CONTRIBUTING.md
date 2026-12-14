# Contributing to the Unified Data Engineering Platform

Contributions are welcome. This guide consolidates the FreshDataPlatform and
ArcaP contribution workflows. Existing copyright, license, and attribution
notices remain in `LICENSE` and applicable source files.

## Before contributing

1. Check existing issues and use the GitHub issue templates.
2. Create a focused feature branch; do not commit directly to `main`.
3. Follow the conventions in the affected module.
4. Add or update tests and documentation.
5. Never commit credentials, tokens, private keys, production data, or populated
   environment files.

## Development setup

Configure Git identity and create a virtual environment appropriate to the
platform's supported Python version. Install the dependencies needed by the
area being changed, for example:

```bash
python -m venv .venv
. .venv/bin/activate
python -m pip install -e ".[dev]"
```

Install optional pipeline, dbt, Dremio, PostgreSQL, Superset, or metadata
dependencies only when required by the component under development. Follow the
component-specific setup documentation.

## Code and documentation standards

- Python: follow the repository's lint and formatting configuration.
- SQL/dbt: use lowercase snake_case names and document models/columns.
- YAML: use consistent two-space indentation.
- Add tests for new behavior and update operational documentation.
- Keep secrets in approved environment or secret-manager mechanisms.

## Verification

Run the checks relevant to your changes:

```bash
make lint
make test
make schema-validate
python -m pytest tests/
```

For dbt changes, run `dbt deps`, `dbt parse`, `dbt compile`, and applicable
`dbt test` commands against the intended adapter/target. For platform-impacting
changes, run the relevant QA, integration, and end-to-end checks. Do not report
checks as passing unless their output has been inspected.

## DCO sign-off

FreshDataPlatform's Developer Certificate of Origin requirement is retained.
Commits to which that policy applies must include a `Signed-off-by:` line:

```bash
git commit -s -m "Your commit message"
git log -1 --pretty=%B
```

## Third-party license review

When changing runtime images or major dependencies, review their upstream
license terms and update `THIRD_PARTY_LICENSES.md` where required. Run the
repository's license-risk check when available. Do not introduce a new
restrictive or source-available component without documenting the impact.

## Pull requests

Use the unified pull request template. Include a concise summary, affected
components, tests and CI evidence, security/data implications, rollback plan,
and observability impact. Address reviewer feedback before merge.

## Reporting issues and security concerns

Use the provided issue templates for ordinary defects and feature requests.
Do not disclose vulnerabilities in public issues; follow `SECURITY.md` for
private reporting.


## Français — Résumé des contributions

Les contributions sont les bienvenues. Créez une branche dédiée, consultez les
issues existantes, ajoutez les tests et mettez à jour la documentation. Ne
publiez jamais de secrets, de clés privées ou de données sensibles. Exécutez
les vérifications adaptées au composant (tests Python, lint, validation des
schémas et tests dbt sur la cible PostgreSQL ou Dremio concernée). Les commits
soumis à la politique DCO de FreshDataPlatform doivent inclure une ligne
`Signed-off-by:`. Pour les vulnérabilités, n'ouvrez pas d'issue publique :
suivez la procédure privée décrite dans `SECURITY.md`. Les dépendances et
images tierces doivent faire l'objet d'une vérification de licence et de sécurité.
