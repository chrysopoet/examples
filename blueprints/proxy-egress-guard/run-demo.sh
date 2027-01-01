#!/bin/sh
# Standalone Proxy Egress Guard blueprint:
# Proves the child never sees the raw secret value and disallowed hosts are
# refused locally by poet-proxy with an actionable policy_line decision.
set -eu

DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
POET_PROXY=${POET_PROXY_BIN:-$(command -v poet-proxy)}
TMP=$(mktemp -d /tmp/chrysopoet-proxy-demo.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

echo "==> Running child under poet-proxy with secret placeholder and default-deny egress"
# Inner /bin/sh intentionally expands DEMO_SECRET and $code inside the single-quoted command.
# shellcheck disable=SC2016
DEMO_SECRET="super-secret-value-never-exposed-to-child" \
  "$POET_PROXY" run --policy "$DIR/network.toml" --json -- \
  /bin/sh -c '
    set -eu
    # 1. Child sees only the placeholder value under DEMO_SECRET, never the real secret:
    [ "${DEMO_SECRET:-}" = "POET_PROXY_PLACEHOLDER_DEMO_SECRET" ] || {
      echo "expected DEMO_SECRET placeholder, got: ${DEMO_SECRET:-<unset>}" >&2
      exit 1
    }
    # 2. Request to disallowed host is refused by poet-proxy immediately (HTTP 403):
    code=$(curl -sS -o /dev/null -w "%{http_code}" http://untrusted.example.invalid/ 2>/dev/null || true)
    [ "$code" = "403" ] || { echo "expected HTTP 403 from poet-proxy, got $code" >&2; exit 1; }
  ' > "$TMP/proxy.json"

jq -e '
  .exit == 0 and
  ([.decisions[] | select(.host == "untrusted.example.invalid" and .allowed == false)] | length) >= 1
' "$TMP/proxy.json" >/dev/null

echo "PASS: proxy-egress-guard withheld secret and denied untrusted.example.invalid"
