#!/bin/sh
# One rollout worker invoked by poet-eval for the local-parallel-rollouts blueprint.
set -eu

ARM="$1"
POET_FILTER=${POET_FILTER_BIN:-$(command -v poet-filter)}
POET_BUDGET=${POET_BUDGET_BIN:-$(command -v poet-budget)}

# Acquire a poet-budget permit for this rollout worker and release it on exit.
ADMIT=$("$POET_BUDGET" admit --pid "$$" --consumer rollout-worker \
  --each-memory 64MiB --memory 16GiB --disk 100GiB --json)
PERMIT_ID=$(printf '%s' "$ADMIT" | jq -r '.permit.id')
trap '"$POET_BUDGET" release "$PERMIT_ID" >/dev/null 2>&1 || true' EXIT

# Generate a deterministic noisy cargo test log with 250 passing tests and 1 failure.
RAW=$(python3 - <<'PY'
lines = ["running 251 tests"]
for i in range(250):
    lines.append(f"test suite::passes_{i:03d} ... ok")
lines += [
    "test suite::broken_case ... FAILED",
    "",
    "failures:",
    "---- suite::broken_case stdout ----",
    "thread 'suite::broken_case' panicked at src/lib.rs:42:9:",
    "assertion `left == right` failed",
    "  left: 1",
    " right: 2",
    "",
    "test result: FAILED. 250 passed; 1 failed; 0 ignored",
]
print("\n".join(lines))
PY
)

if [ "$ARM" = "filtered" ]; then
  OUT=$(printf '%s\n' "$RAW" | "$POET_FILTER" filter --command "cargo test" --budget 400)
else
  OUT="$RAW"
fi

CHARS=$(printf '%s' "$OUT" | wc -m | tr -d ' ')
if printf '%s\n' "$OUT" | grep -q "suite::broken_case" && printf '%s\n' "$OUT" | grep -q "panicked at src/lib.rs:42:9"; then
  FAILURE_KEPT="true"
else
  FAILURE_KEPT="false"
fi

python3 - "$ARM" "$CHARS" "$FAILURE_KEPT" <<'PY'
import json, sys
arm, chars, kept = sys.argv[1], int(sys.argv[2]), sys.argv[3] == "true"
print(json.dumps({
    "measurement": "rollout-eval",
    "group": arm,
    "conditions": {"arm": arm},
    "observations": [
        {"kind": "number", "name": "output_chars", "unit": "chars", "value": chars, "better": "lower"},
        {"kind": "flag", "name": "failure_kept", "value": kept},
    ],
}))
PY
