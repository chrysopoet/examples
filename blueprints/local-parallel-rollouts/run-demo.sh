#!/bin/sh
# Local Parallel Rollouts blueprint:
# Runs a 2-arm A/B experiment via poet-eval with poet-budget-gated workers and
# poet-filter output filtering, then verifies the Mann-Whitney U verdict.
set -eu

DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
POET_EVAL=${POET_EVAL_BIN:-$(command -v poet-eval)}
POET_FILTER=${POET_FILTER_BIN:-$(command -v poet-filter)}
POET_BUDGET=${POET_BUDGET_BIN:-$(command -v poet-budget)}
export POET_FILTER_BIN="$POET_FILTER"
export POET_BUDGET_BIN="$POET_BUDGET"

TMP=$(mktemp -d /tmp/chrysopoet-rollouts.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/home"
export HOME="$TMP/home"
DB="$TMP/runs.db"

cd "$DIR"

echo "==> 1. Checking poet-eval spec"
"$POET_EVAL" --db "$DB" spec check bench.toml >/dev/null

echo "==> 2. Running 2-arm rollout evaluation (baseline vs filtered, 6 runs each)"
"$POET_EVAL" --db "$DB" --json spec run bench.toml > "$TMP/run.json"
BATCH=$(jq -r '.batch' "$TMP/run.json")
[ -n "$BATCH" ] && [ "$BATCH" != "null" ]

echo "==> 3. Comparing output_chars across arms (Mann-Whitney U, two-sided)"
"$POET_EVAL" --db "$DB" --json compare \
  --batch "$BATCH" --measurement rollout-eval \
  --observation output_chars --a baseline --b filtered > "$TMP/compare.json"

jq -e '
  .b.number.median < .a.number.median and
  .p_value <= 0.05
' "$TMP/compare.json" >/dev/null

"$POET_EVAL" --db "$DB" --json summary \
  --batch "$BATCH" --measurement rollout-eval \
  --observation failure_kept > "$TMP/summary.json"
jq -e '
  (.summaries | length) == 1 and
  (.summaries[0].groups | length) == 2 and
  all(.summaries[0].groups[]; .flags.completed == 6 and .flags.total == 6)
' "$TMP/summary.json" >/dev/null

A_MED=$(jq -r '.a.number.median' "$TMP/compare.json")
B_MED=$(jq -r '.b.number.median' "$TMP/compare.json")
P_VAL=$(jq -r '.p_value' "$TMP/compare.json")
echo "PASS: local-parallel-rollouts baseline=${A_MED} chars vs filtered=${B_MED} chars (p=${P_VAL}), 100% failures preserved"
