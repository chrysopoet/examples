#!/bin/sh
# Verifies all Wave 1 blueprints end-to-end.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)

echo "=== 1/5 Sandboxed Agent Runner ==="
"$ROOT/blueprints/sandboxed-agent-runner/run-demo.sh"

echo "=== 2/5 Parallel Isolated Eval Runner ==="
"$ROOT/blueprints/parallel-isolated-eval-runner/run-eval.sh"

if [ -n "${SPILE_BIN:-}" ] || command -v spile >/dev/null 2>&1; then
  echo "=== 3/5 Spile Egress Guard ==="
  "$ROOT/blueprints/spile-egress-guard/run-demo.sh"
else
  echo "=== 3/5 Spile Egress Guard (skipped: set SPILE_BIN or install spile) ==="
fi

if { [ -n "${RECIPEBOOK_BIN:-}" ] || command -v recipebook >/dev/null 2>&1; } && \
   { [ -n "${DAMPER_BIN:-}" ] || command -v damper >/dev/null 2>&1; }; then
  echo "=== 4/5 Hardware-Aware Model Launcher ==="
  "$ROOT/blueprints/hardware-aware-model-launcher/run-demo.sh"
else
  echo "=== 4/5 Hardware-Aware Model Launcher (skipped: install recipebook & damper or set RECIPEBOOK_BIN/DAMPER_BIN) ==="
fi

if { [ -n "${LEDGERBOOK_BIN:-}" ] || command -v ledgerbook >/dev/null 2>&1; } && \
   { [ -n "${CONDENSER_BIN:-}" ] || command -v condenser >/dev/null 2>&1; } && \
   { [ -n "${DAMPER_BIN:-}" ] || command -v damper >/dev/null 2>&1; }; then
  echo "=== 5/5 Local Parallel Rollouts ==="
  "$ROOT/blueprints/local-parallel-rollouts/run-demo.sh"
else
  echo "=== 5/5 Local Parallel Rollouts (skipped: install ledgerbook, condenser & damper or set *_BIN) ==="
fi

echo "ALL ENABLED BLUEPRINTS PASSED"
