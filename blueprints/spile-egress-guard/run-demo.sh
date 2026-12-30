#!/bin/sh
# Standalone Spile Egress Guard blueprint:
# Proves the child never sees the raw secret value and disallowed hosts are
# refused locally by spile with an actionable policy_line decision.
set -eu

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
SPILE=${SPILE_BIN:-$(command -v spile)}
TMP=$(mktemp -d /tmp/chrysopoet-spile-demo.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

echo "==> Running child under spile with secret placeholder and default-deny egress"
DEMO_SECRET="super-secret-value-never-exposed-to-child" \
  "$SPILE" run --policy "$DIR/network.toml" --json -- \
  /bin/sh -c '
    set -eu
    # 1. Child sees only the placeholder value under DEMO_SECRET, never the real secret:
    [ "${DEMO_SECRET:-}" = "SPILE_PLACEHOLDER_DEMO_SECRET" ] || {
      echo "expected DEMO_SECRET placeholder, got: ${DEMO_SECRET:-<unset>}" >&2
      exit 1
    }
    # 2. Request to disallowed host is refused by spile immediately (HTTP 403):
    code=$(curl -sS -o /dev/null -w "%{http_code}" http://untrusted.example.invalid/ 2>/dev/null || true)
    [ "$code" = "403" ] || { echo "expected HTTP 403 from spile, got $code" >&2; exit 1; }
  ' > "$TMP/spile.json"

jq -e '
  .exit == 0 and
  ([.decisions[] | select(.host == "untrusted.example.invalid" and .allowed == false)] | length) >= 1
' "$TMP/spile.json" >/dev/null

echo "PASS: spile-egress-guard withheld secret and denied untrusted.example.invalid"
