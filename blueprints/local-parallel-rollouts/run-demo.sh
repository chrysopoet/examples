#!/bin/sh
# Local Parallel Rollouts blueprint:
# Runs a 2-arm A/B experiment via ledgerbook with damper-gated workers and
# condenser output filtering, then verifies the Mann-Whitney U verdict.
set -eu

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
LEDGERBOOK=${LEDGERBOOK_BIN:-$(command -v ledgerbook)}
CONDENSER=${CONDENSER_BIN:-$(command -v condenser)}
DAMPER=${DAMPER_BIN:-$(command -v damper)}
export CONDENSER_BIN="$CONDENSER"
export DAMPER_BIN="$DAMPER"

TMP=$(mktemp -d /tmp/chrysopoet-rollouts.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/home"
export HOME="$TMP/home"
DB="$TMP/runs.db"

cd "$DIR"

echo "==> 1. Checking ledgerbook spec"
"$LEDGERBOOK" --db "$DB" spec check bench.toml >/dev/null

echo "==> 2. Running 2-arm rollout evaluation (baseline vs condensed, 6 runs each)"
"$LEDGERBOOK" --db "$DB" --json spec run bench.toml > "$TMP/run.json"
BATCH=$(jq -r '.batch' "$TMP/run.json")
[ -n "$BATCH" ] && [ "$BATCH" != "null" ]

echo "==> 3. Comparing output_chars across arms (Mann-Whitney U, two-sided)"
"$LEDGERBOOK" --db "$DB" --json compare \
  --batch "$BATCH" --measurement rollout-eval \
  --observation output_chars --a baseline --b condensed > "$TMP/compare.json"

jq -e '
  .b.number.median < .a.number.median and
  .p_value <= 0.05
' "$TMP/compare.json" >/dev/null

"$LEDGERBOOK" --db "$DB" --json summary \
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
echo "PASS: local-parallel-rollouts baseline=${A_MED} chars vs condensed=${B_MED} chars (p=${P_VAL}), 100% failures preserved"
