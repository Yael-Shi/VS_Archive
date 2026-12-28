#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT

mkdir -p \
  "$TEST_DIR/scripts" \
  "$TEST_DIR/app/backend" \
  "$TEST_DIR/infra" \
  "$TEST_DIR/bin"

cp "$ROOT_DIR/scripts/local_check.sh" "$TEST_DIR/scripts/"

cat > "$TEST_DIR/bin/poetry" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail

command_key="$(basename "$PWD"):$*"
printf '%s\n' "$command_key" >> "$MOCK_LOG"

if [[ "$command_key" == "${MOCK_FAIL:-}" ]]; then
  exit 17
fi
MOCK

cat > "$TEST_DIR/bin/gitleaks" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail

if [[ "${MOCK_FAIL:-}" == "gitleaks" ]]; then
  exit 17
fi
MOCK

chmod +x "$TEST_DIR/bin/poetry" "$TEST_DIR/bin/gitleaks"

run_case() {
  local name="$1"
  local expected="$2"
  local strict="$3"
  local failure="$4"
  local secrets="${5:-0}"
  local actual=0

  if PATH="$TEST_DIR/bin:$PATH" \
     MOCK_FAIL="$failure" \
     MOCK_LOG="$TEST_DIR/$name.commands" \
     FAIL_ON_WARNINGS="$strict" \
     RUN_SECRETS="$secrets" \
     bash "$TEST_DIR/scripts/local_check.sh" \
       > "$TEST_DIR/$name.log" 2>&1; then
    actual=0
  else
    actual=$?
  fi

  if [[ "$actual" != "$expected" ]]; then
    printf 'FAIL: %s (expected %s, got %s)\n' \
      "$name" "$expected" "$actual"
    cat "$TEST_DIR/$name.log"
    exit 1
  fi

  printf 'PASS: %s\n' "$name"
}

run_case all_pass 0 0 ""

run_case advisory_ruff_failure 0 0 \
  "backend:run ruff check ."

run_case required_pytest_failure 1 0 \
  "backend:run pytest -q"

run_case required_django_failure 1 0 \
  "backend:run python manage.py check"

run_case strict_pyright_failure 1 1 \
  "backend:run pyright"

run_case strict_mypy_failure 1 1 \
  "backend:run mypy ."

run_case backend_install_failure 1 0 \
  "backend:install --no-interaction --no-root"

if grep -q '^backend:run ' "$TEST_DIR/backend_install_failure.commands"; then
  echo "FAIL: backend checks ran after dependency installation failed"
  exit 1
fi

grep -Fxq "infra:install --no-interaction --no-root" \
  "$TEST_DIR/backend_install_failure.commands"

echo "PASS: backend dependency failure does not prevent infrastructure checks"

run_case infra_install_failure 1 0 \
  "infra:install --no-interaction --no-root"

if grep -q '^infra:run ' "$TEST_DIR/infra_install_failure.commands"; then
  echo "FAIL: infrastructure checks ran after dependency installation failed"
  exit 1
fi

echo "PASS: infrastructure checks skipped after dependency failure"

echo
run_case requested_secrets_scan_success 0 0 "" 1
run_case requested_secrets_scan_failure 1 0 "gitleaks" 1
run_case disabled_secrets_scan 0 0 "gitleaks" 0
run_case invalid_strict_mode 1 2 ""
run_case invalid_secrets_mode 1 0 "" 2

echo "All local_check regression tests passed."
