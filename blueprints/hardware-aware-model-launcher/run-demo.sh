#!/bin/sh
# Hardware-Aware Model Launcher blueprint:
# Inspects a model with poet-fit without loading weights, predicts RAM/KV-cache
# fit with poet-fit-calc, verifies shortfall explanation on a tight budget, and
# claims + releases a crash-safe memory permit via poet-budget.
set -eu

POET_FIT=${POET_FIT_BIN:-$(command -v poet-fit)}
POET_BUDGET=${POET_BUDGET_BIN:-$(command -v poet-budget)}
TMP=$(mktemp -d /tmp/chrysopoet-model-launcher.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/home"
export HOME="$TMP/home"

echo "==> 1. Generating a synthetic GGUF v3 fixture (32 layers, 8 KV heads, head_dim 128, 4096 ctx)"
python3 - "$TMP/model.gguf" <<'PY'
import struct, sys

out = bytearray(b"GGUF")
out += struct.pack("<IQQ", 3, 0, 6)  # version=3, tensors=0, kv_count=6

def put_str(buf, s):
    b = s.encode("utf-8")
    buf += struct.pack("<Q", len(b)) + b

def put_kv_str(buf, k, v):
    put_str(buf, k)
    buf += struct.pack("<I", 8)  # GGUF_TYPE_STRING
    put_str(buf, v)

def put_kv_u32(buf, k, v):
    put_str(buf, k)
    buf += struct.pack("<II", 4, v)  # GGUF_TYPE_UINT32

put_kv_str(out, "general.architecture", "llama")
put_kv_u32(out, "llama.block_count", 32)
put_kv_u32(out, "llama.context_length", 4096)
put_kv_u32(out, "llama.attention.head_count_kv", 8)
put_kv_u32(out, "llama.attention.key_length", 128)
put_kv_u32(out, "llama.attention.value_length", 128)

with open(sys.argv[1], "wb") as f:
    f.write(out)
PY

echo "==> 2. Inspecting model facts without loading weights"
"$POET_FIT" show "$TMP/model.gguf" --inspect --json > "$TMP/facts.json"
jq -e '
  ([.facts[] | select(.fact == "architecture" and .value == "llama")] | length) == 1 and
  ([.facts[] | select(.fact == "trained_context" and .value == 4096)] | length) == 1 and
  ([.facts[] | select(.fact == "cache_bytes_per_token" and .value > 0)] | length) == 1
' "$TMP/facts.json" >/dev/null

echo "==> 3. Finding largest fitting context for llama.cpp within an 8 GiB budget"
"$POET_FIT" fit "$TMP/model.gguf" --engine llama.cpp --budget 8GiB --json > "$TMP/fit.json"
jq -e '
  .context == 4096 and
  .estimate.total_bytes > 0 and
  .margin_bytes > 0
' "$TMP/fit.json" >/dev/null
NEEDED_BYTES=$(jq -r '.estimate.total_bytes' "$TMP/fit.json")

echo "==> 4. Verifying pre-load refusal diagnostics on an impossible 1 MiB budget"
"$POET_FIT" check "$TMP/model.gguf" --engine llama.cpp --context 4096 --budget 1MiB --explain --json > "$TMP/shortfall.json"
jq -e '
  .result.fits == false and
  .shortfall_bytes > 0
' "$TMP/shortfall.json" >/dev/null

echo "==> 5. Claiming a poet-budget memory permit for ${NEEDED_BYTES} bytes"
"$POET_BUDGET" admit --pid "$$" --consumer model-launcher \
  --each-memory "${NEEDED_BYTES}B" --memory 16GiB --disk 100GiB --json > "$TMP/admit.json"
PERMIT_ID=$(jq -r '.permit.id' "$TMP/admit.json")
[ -n "$PERMIT_ID" ] && [ "$PERMIT_ID" != "null" ]

"$POET_BUDGET" list --memory 16GiB --disk 100GiB --json > "$TMP/list.json"
jq -e --arg id "$PERMIT_ID" '
  ([.permits[] | select(.id == $id and .consumer == "model-launcher")] | length) == 1
' "$TMP/list.json" >/dev/null

echo "==> 6. Releasing permit $PERMIT_ID"
"$POET_BUDGET" release "$PERMIT_ID" --json >/dev/null
"$POET_BUDGET" list --memory 16GiB --disk 100GiB --json > "$TMP/list-after.json"
jq -e --arg id "$PERMIT_ID" '
  ([.permits[] | select(.id == $id)] | length) == 0
' "$TMP/list-after.json" >/dev/null

echo "PASS: hardware-aware-model-launcher inspected GGUF, fit 4096 ctx (${NEEDED_BYTES} B), and gated admission with poet-budget"
