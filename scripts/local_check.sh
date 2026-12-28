#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

FAIL_ON_WARNINGS="${FAIL_ON_WARNINGS:-0}"
RUN_SECRETS="${RUN_SECRETS:-0}"

BACKEND_DIR="$ROOT_DIR/app/backend"
INFRA_DIR="$ROOT_DIR/infra"

log()  { printf "\n==> %s\n" "$*"; }
ok()   { printf "✅ %s\n" "$*"; }
warn() { printf "⚠️  %s\n" "$*"; }
err()  { printf "❌ %s\n" "$*"; }

run_in() {
  local dir="$1"
  shift
  (cd "$dir" && "$@")
}

FAILURES=0
WARNINGS=0

run_step() {
  local severity="$1"
  local name="$2"
  shift 2

  log "$name"

  if "$@"; then
    ok "$name"
    return 0
  fi

  if [[ "$severity" == "required" || "$FAIL_ON_WARNINGS" == "1" ]]; then
    FAILURES=$((FAILURES + 1))
    err "$name (see details above)"
  else
    WARNINGS=$((WARNINGS + 1))
    warn "$name (see details above)"
  fi

  return 1
}

run_required_step() {
  run_step required "$@"
}

run_advisory_step() {
  run_step advisory "$@"
}

maybe_secrets_scan() {
  if [[ "$RUN_SECRETS" != "1" ]]; then
    log "Secrets scan disabled (set RUN_SECRETS=1 to enable)"
    return 0
  fi

  if ! command -v gitleaks >/dev/null 2>&1; then
    FAILURES=$((FAILURES + 1))
    err "Secrets scan requested but gitleaks is not installed"
    return 0
  fi

  run_required_step "Secrets scan (gitleaks)" \
    gitleaks detect --source "$ROOT_DIR" --no-git || :
}

backend_checks() {
  log "Backend checks: $BACKEND_DIR"

  if ! run_required_step "Backend: poetry install" \
    run_in "$BACKEND_DIR" poetry install --no-interaction --no-root; then
    warn "Skipping backend checks: dependency installation failed"
    return 0
  fi

  run_required_step "Backend: django check" \
    run_in "$BACKEND_DIR" poetry run python manage.py check || :

  run_required_step "Backend: pytest" \
    run_in "$BACKEND_DIR" poetry run pytest -q || :

  run_advisory_step "Backend: ruff format --check" \
    run_in "$BACKEND_DIR" poetry run ruff format --check . || :

  run_advisory_step "Backend: ruff check" \
    run_in "$BACKEND_DIR" poetry run ruff check . || :

  run_advisory_step "Backend: pyright" \
    run_in "$BACKEND_DIR" poetry run pyright || :

  run_advisory_step "Backend: mypy (django-stubs)" \
    run_in "$BACKEND_DIR" poetry run mypy . || :
}

infra_checks() {
  log "Infra checks: $INFRA_DIR"

  if ! run_required_step "Infra: poetry install" \
    run_in "$INFRA_DIR" poetry install --no-interaction --no-root; then
    warn "Skipping infrastructure checks: dependency installation failed"
    return 0
  fi

  run_advisory_step "Infra: ruff format --check" \
    run_in "$INFRA_DIR" poetry run ruff format --check . || :

  run_advisory_step "Infra: ruff check" \
    run_in "$INFRA_DIR" poetry run ruff check . || :

  run_advisory_step "Infra: pyright" \
    run_in "$INFRA_DIR" poetry run pyright || :
}

if [[ "$FAIL_ON_WARNINGS" != "0" && "$FAIL_ON_WARNINGS" != "1" ]]; then
  err "FAIL_ON_WARNINGS must be 0 or 1"
  exit 1
fi

if [[ "$RUN_SECRETS" != "0" && "$RUN_SECRETS" != "1" ]]; then
  err "RUN_SECRETS must be 0 or 1"
  exit 1
fi

log "Local checks (FAIL_ON_WARNINGS=$FAIL_ON_WARNINGS, RUN_SECRETS=$RUN_SECRETS)"

maybe_secrets_scan
backend_checks
infra_checks

log "Summary"
printf "Failures: %s\nWarnings: %s\n" "$FAILURES" "$WARNINGS"

if [[ "$FAILURES" -gt 0 ]]; then
  err "Checks failed"
  exit 1
fi

if [[ "$WARNINGS" -gt 0 ]]; then
  warn "All required checks passed; advisory checks reported warnings"
else
  ok "All checks passed"
fi

exit 0
