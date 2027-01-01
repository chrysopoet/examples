#!/bin/sh
# Verifies all enabled Chrysopoet blueprints end-to-end.
set -eu

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)

if [ -n "${POET_SANDBOX_BIN:-}" ] || command -v poet-sandbox >/dev/null 2>&1; then
  echo "=== 1/5 Sandboxed Agent Runner ==="
  "$ROOT/blueprints/sandboxed-agent-runner/run-demo.sh"

  echo "=== 2/5 Parallel Isolated Eval Runner ==="
  "$ROOT/blueprints/parallel-isolated-eval-runner/run-eval.sh"
else
  echo "=== 1-2/5 Sandbox blueprints (skipped: install poet-sandbox or set POET_SANDBOX_BIN) ==="
fi

if [ -n "${POET_PROXY_BIN:-}" ] || command -v poet-proxy >/dev/null 2>&1; then
  echo "=== 3/5 Proxy Egress Guard ==="
  "$ROOT/blueprints/proxy-egress-guard/run-demo.sh"
else
  echo "=== 3/5 Proxy Egress Guard (skipped: set POET_PROXY_BIN or install poet-proxy) ==="
fi

if { [ -n "${POET_FIT_BIN:-}" ] || command -v poet-fit >/dev/null 2>&1; } && \
   { [ -n "${POET_BUDGET_BIN:-}" ] || command -v poet-budget >/dev/null 2>&1; }; then
  echo "=== 4/5 Hardware-Aware Model Launcher ==="
  "$ROOT/blueprints/hardware-aware-model-launcher/run-demo.sh"
else
  echo "=== 4/5 Hardware-Aware Model Launcher (skipped: install poet-fit & poet-budget or set POET_FIT_BIN/POET_BUDGET_BIN) ==="
fi

if { [ -n "${POET_EVAL_BIN:-}" ] || command -v poet-eval >/dev/null 2>&1; } && \
   { [ -n "${POET_FILTER_BIN:-}" ] || command -v poet-filter >/dev/null 2>&1; } && \
   { [ -n "${POET_BUDGET_BIN:-}" ] || command -v poet-budget >/dev/null 2>&1; }; then
  echo "=== 5/5 Local Parallel Rollouts ==="
  "$ROOT/blueprints/local-parallel-rollouts/run-demo.sh"
else
  echo "=== 5/5 Local Parallel Rollouts (skipped: install poet-eval, poet-filter & poet-budget or set POET_*_BIN) ==="
fi

echo "ALL ENABLED BLUEPRINTS PASSED"
