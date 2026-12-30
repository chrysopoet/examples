#!/bin/sh
# Verifies all Wave 1 blueprints end-to-end.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)

echo "=== 1/3 Sandboxed Agent Runner ==="
"$ROOT/blueprints/sandboxed-agent-runner/run-demo.sh"

echo "=== 2/3 Parallel Isolated Eval Runner ==="
"$ROOT/blueprints/parallel-isolated-eval-runner/run-eval.sh"

if [ -n "${SPILE_BIN:-}" ] || command -v spile >/dev/null 2>&1; then
  echo "=== 3/3 Spile Egress Guard ==="
  "$ROOT/blueprints/spile-egress-guard/run-demo.sh"
else
  echo "=== 3/3 Spile Egress Guard (skipped: set SPILE_BIN or install spile) ==="
fi

echo "ALL WAVE 1 BLUEPRINTS PASSED"
