#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PASS=0
WARN=0
FAIL=0

pass() { printf 'PASS  %s\n' "$1"; PASS=$((PASS + 1)); }
warn() { printf 'WAIT  %s\n' "$1"; WARN=$((WARN + 1)); }
fail() { printf 'FAIL  %s\n' "$1"; FAIL=$((FAIL + 1)); }

echo "Unified Data Engineering integration validation"
echo "Repository: $(git rev-parse --show-toplevel 2>/dev/null || printf 'not a git checkout')"
echo "Branch: $(git branch --show-current 2>/dev/null || printf 'unknown')"
echo

EXPECTED_BRANCH="integration/unified-data-engineering"
CURRENT_BRANCH="$(git branch --show-current 2>/dev/null || true)"
if [[ "$CURRENT_BRANCH" == "$EXPECTED_BRANCH" ]]; then
  pass "running on the protected integration branch"
else
  fail "expected branch $EXPECTED_BRANCH, got ${CURRENT_BRANCH:-detached/unknown}"
fi

COMMON_FILES=(
  ".github/CODEOWNERS"
  ".github/ISSUE_TEMPLATE/bug_report.md"
  ".github/ISSUE_TEMPLATE/feature_request.md"
  ".github/PULL_REQUEST_TEMPLATE.md"
  ".gitignore"
  "CONTRIBUTING.md"
  "LICENSE"
  "Makefile"
  "README.md"
  "SECURITY.md"
  "dbt/README.md"
  "dbt/dbt_project.yml"
  "dbt/macros/generate_schema_name.sql"
  "dbt/package-lock.yml"
  "dbt/packages.yml"
  "docker-compose.yml"
  "k8s/README.md"
  "pyproject.toml"
  "scripts/README.md"
)
missing=0
for f in "${COMMON_FILES[@]}"; do
  if [[ -s "$f" ]]; then
    pass "file exists: $f"
  else
    fail "missing or empty: $f"
    missing=$((missing + 1))
  fi
done

if command -v git >/dev/null 2>&1; then
  if git diff --check; then pass "working tree whitespace/conflict check"; else fail "git diff --check"; fi
  if git remote get-url origin >/dev/null 2>&1; then
    if git fetch origin main --quiet; then
      if git diff --check origin/main...HEAD; then pass "integration branch diff whitespace/conflict check"; else fail "integration branch diff check"; fi
    for f in "${COMMON_FILES[@]}"; do
      if git diff --quiet origin/main...HEAD -- "$f"; then
        fail "shared path is unchanged from origin/main: $f"
      else
        diff_status=$?
        if [[ "$diff_status" -eq 1 ]]; then
          pass "shared path updated: $f"
        else
          fail "could not compare shared path against origin/main: $f"
        fi
      fi
    done
    else
      warn "could not fetch origin/main; branch-wide diff check deferred"
    fi
  else
    warn "origin remote missing; branch-wide diff check deferred"
  fi
fi

if command -v python3 >/dev/null 2>&1; then
  if python3 - <<'PY'
import sys
try:
    import tomllib
except ModuleNotFoundError:
    try:
        import tomli as tomllib
    except ModuleNotFoundError:
        print("tomllib/tomli unavailable", file=sys.stderr)
        raise SystemExit(2)
with open("pyproject.toml", "rb") as f:
    tomllib.load(f)
print("pyproject.toml parsed")
PY
  then pass "pyproject.toml syntax"; else fail "pyproject.toml syntax/parser unavailable"; fi

  if python3 - <<'PY'
from pathlib import Path
try:
    import yaml
except ModuleNotFoundError:
    print("PyYAML unavailable")
    raise SystemExit(2)
files = [
    "dbt/dbt_project.yml",
    "dbt/packages.yml",
    "dbt/package-lock.yml",
    "dbt/profiles.yml",
    "docker-compose.yml",
]
for name in files:
    with open(name, encoding="utf-8") as f:
        yaml.safe_load(f)
    print("parsed:", name)
PY
  then pass "YAML syntax for dbt and Docker Compose files"; else fail "YAML syntax/parser check"; fi

  if python3 -m compileall -q airflow dags ops shared pipelines scripts src tests 2>/dev/null; then
    pass "Python source syntax compilation"
  else
    warn "Python compileall skipped or found issues; inspect the output with python3 -m compileall airflow dags ops shared pipelines scripts src tests"
  fi
else
  warn "Python 3 unavailable; TOML/YAML/Python syntax checks deferred"
fi

if command -v make >/dev/null 2>&1; then
  if make -n help >/dev/null; then pass "Makefile parse/help dry-run"; else fail "Makefile parse"; fi
else
  warn "make unavailable; Makefile validation deferred"
fi

if command -v python3 >/dev/null 2>&1; then
  if python3 -m pip check >/dev/null 2>&1; then pass "installed Python dependency consistency"; else warn "pip check unavailable or installed environment has dependency conflicts"; fi
  if python3 -m pytest --version >/dev/null 2>&1; then
    if python3 -m pytest --confcutdir=tests/unit tests/unit/test_integration_safety_gates.py -q; then pass "integration safety regression tests"; else fail "integration safety regression tests"; fi
  else
    warn "pytest unavailable; Python unit tests deferred"
  fi
fi

if command -v ruff >/dev/null 2>&1; then
  if ruff check shared pipelines scripts tests; then pass "Ruff static analysis"; else fail "Ruff static analysis"; fi
else
  warn "Ruff unavailable; static lint deferred"
fi

if command -v gitleaks >/dev/null 2>&1; then
  if gitleaks detect --no-git --source . --redact; then pass "Gitleaks working-tree secret scan"; else fail "Gitleaks secret scan"; fi
else
  warn "Gitleaks unavailable; secret scan deferred"
fi

if [[ -f .env ]]; then
  if grep -Eq '=(REPLACE_WITH_|change_me|admin$|demo$)' .env; then
    warn ".env still contains sample placeholders/defaults; replace them before starting services"
  else
    pass ".env does not contain obvious sample placeholder values"
  fi
else
  warn ".env not found; copy .env.template to .env and set unique secrets before Compose startup"
fi

if command -v docker >/dev/null 2>&1; then
  if docker compose version >/dev/null 2>&1; then
    if docker compose config --quiet; then
      pass "docker compose config"
      if docker compose config --services >/dev/null; then pass "unified Compose service graph"; else fail "Compose service graph"; fi
    else
      fail "docker compose config"
    fi
  else
    warn "Docker Compose v2 unavailable; Compose validation deferred"
  fi
else
  warn "Docker unavailable; Compose/runtime health checks deferred"
fi

if command -v dbt >/dev/null 2>&1; then
  if dbt deps --project-dir dbt --profiles-dir dbt; then
    pass "dbt deps / generated package lock"
  else
    fail "dbt deps; inspect network/package resolution"
  fi
  if dbt parse --project-dir dbt --profiles-dir dbt; then
    pass "dbt project parse (default PostgreSQL profile)"
  else
    fail "dbt parse"
  fi
  if python3 - <<'PY'
try:
    import dbt.adapters.dremio
except Exception:
    raise SystemExit(1)
print("dbt-dremio adapter installed")
PY
  then
    if dbt parse --project-dir dbt --profiles-dir dbt --target dremio; then
      pass "dbt project parse (Dremio profile)"
    else
      fail "Dremio-target dbt parse"
    fi
  else
    warn "dbt-dremio adapter not installed; Dremio-target checks deferred"
  fi
else
  warn "dbt unavailable; run dbt deps and dbt parse after installing project extras"
fi

echo
printf 'RESULT: %s PASS, %s WAIT, %s FAIL\n' "$PASS" "$WARN" "$FAIL"
if (( FAIL > 0 )); then exit 1; fi
if (( WARN > 0 )); then exit 2; fi
exit 0
