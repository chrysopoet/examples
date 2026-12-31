#!/bin/sh
# Parallel Isolated Eval Runner blueprint:
# Warms a single VM and forks 4 competing candidate fixes concurrently with
# `poet-sandbox swarm --writable`, grades them in isolation, and picks the winner.
set -eu

SANDBOX=${POET_SANDBOX_BIN:-$(command -v poet-sandbox)}
TMP=$(mktemp -d /tmp/chrysopoet-eval-runner.XXXXXX)
DEMO_HOME="$TMP/home"
PROJ="$TMP/project"

cleanup() {
  if [ -f "$DEMO_HOME/.chrysopoet/poet-sandbox/store-id" ]; then
    sid=$(cat "$DEMO_HOME/.chrysopoet/poet-sandbox/store-id")
    security delete-generic-password -s poet-sandbox -a "${sid}/receipt-key-rfc10073" >/dev/null 2>&1 || true
  fi
  rm -rf "$TMP"
}
trap cleanup EXIT

mkdir -p "$DEMO_HOME/.chrysopoet/poet-sandbox" "$PROJ"
if [ -d "$HOME/.chrysopoet/poet-sandbox/toolchains" ]; then
  ln -s "$HOME/.chrysopoet/poet-sandbox/toolchains" "$DEMO_HOME/.chrysopoet/poet-sandbox/toolchains"
elif [ -d "$HOME/.chrysopoet/ampoule/toolchains" ]; then
  ln -s "$HOME/.chrysopoet/ampoule/toolchains" "$DEMO_HOME/.chrysopoet/poet-sandbox/toolchains"
fi

cat > "$PROJ/calc.sh" <<'EOF'
#!/bin/sh
echo $(($1 + 0))
EOF
cat > "$PROJ/test.sh" <<'EOF'
#!/bin/sh
set -eu
got=$(sh ./calc.sh 21)
[ "$got" = "42" ] || { echo "expected 42, got $got" >&2; exit 1; }
echo "all tests passed"
EOF
chmod +x "$PROJ/calc.sh" "$PROJ/test.sh"

git -C "$PROJ" init -q
git -C "$PROJ" config user.email demo@chrysopoet.invalid
git -C "$PROJ" config user.name demo
git -C "$PROJ" add calc.sh test.sh
git -C "$PROJ" commit -qm init

# Four competing candidate fixes fed concurrently to isolated VM clones:
cat > "$TMP/candidates.txt" <<'EOF'
printf '#!/bin/sh\necho $(($1 + 1))\n' > calc.sh && sh ./test.sh
printf '#!/bin/sh\necho $(($1 - 1))\n' > calc.sh && sh ./test.sh
printf '#!/bin/sh\necho $(($1 * 2))\n' > calc.sh && sh ./test.sh
printf '#!/bin/sh\nexit 99\n' > calc.sh && sh ./test.sh
EOF

echo "==> Running 4 competing candidate fixes concurrently in isolated CoW VM clones"
HOME="$DEMO_HOME" "$SANDBOX" swarm --json --writable --timeout 30s \
  --workspace "$PROJ" --inputs-file "$TMP/candidates.txt" -- /bin/sh > "$TMP/swarm.json"

jq -r '.clones[] | "clone #\(.index): exit=\(.outcome.exit.code) changed=\(.changeset.changed | length) signed=\(.signature != null)"' "$TMP/swarm.json"

# Assert exactly 4 clones ran, only clone #2 (0-indexed third candidate) passed,
# every clone has a signature, and the host project still has the original buggy calc.sh:
jq -e '
  (.clones | length) == 4 and
  ([.clones[] | select(.outcome.exit.code == 0) | .index] == [2]) and
  ([.clones[].signature != null] | all) and
  (.clones[2].changeset.changed | map(.path) | index("calc.sh") != null)
' "$TMP/swarm.json" >/dev/null

# Verify host tree was never mutated by any candidate clone:
if sh "$PROJ/test.sh" >/dev/null 2>&1; then
  echo "host tree should still be untouched until the winning patch is applied" >&2
  exit 1
fi

echo "PASS: parallel-isolated-eval-runner selected clone #2 cleanly in $(jq -r '.elapsed_ms' "$TMP/swarm.json") ms"
