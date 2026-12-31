#!/bin/sh
# Sandboxed Agent Runner blueprint:
# 1. Zero-config CoW run -> diff -> apply -> signed receipt verification
# 2. Session checkpoint -> destructive bash edit -> rewind -> clean state
# 3. Compound shell pipeline via `poet-sandbox exec` -> offline execution + patch
set -eu

SANDBOX=${POET_SANDBOX_BIN:-$(command -v poet-sandbox)}
TMP=$(mktemp -d /tmp/chrysopoet-agent-runner.XXXXXX)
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

git -C "$PROJ" init -q
git -C "$PROJ" config user.email demo@chrysopoet.invalid
git -C "$PROJ" config user.name demo
printf 'version = 1\n' > "$PROJ/app.cfg"
git -C "$PROJ" add app.cfg
git -C "$PROJ" commit -qm init

echo "==> 1. Zero-config CoW run, signed receipt verification, diff, and apply"
HOME="$DEMO_HOME" "$SANDBOX" run --json --workspace "$PROJ" -- /bin/sh -c 'printf "hello from isolated VM\n" > note.txt' > "$TMP/run.json"
jq -e '.outcome.exit.code == 0' "$TMP/run.json" >/dev/null
HOME="$DEMO_HOME" "$SANDBOX" receipt verify --json --file "$TMP/run.json" | jq -e '.valid == true and .this_users_key == true' >/dev/null
# Host tree is still untouched before apply:
[ ! -e "$PROJ/note.txt" ]
HOME="$DEMO_HOME" "$SANDBOX" diff --workspace "$PROJ" | grep -q 'hello from isolated VM'
HOME="$DEMO_HOME" "$SANDBOX" apply --yes --workspace "$PROJ" >/dev/null
grep -qx 'hello from isolated VM' "$PROJ/note.txt"

echo "==> 2. Bash-level checkpoint and rewind"
HOME="$DEMO_HOME" "$SANDBOX" session run --json --workspace "$PROJ" -- /bin/sh -c 'printf "version = 2\n" > app.cfg' >/dev/null
HOME="$DEMO_HOME" "$SANDBOX" session checkpoint --json --workspace "$PROJ" before-experiment | jq -e '.checkpoint.name == "before-experiment"' >/dev/null
# Simulate a destructive agent mistake inside the session:
HOME="$DEMO_HOME" "$SANDBOX" session run --json --workspace "$PROJ" -- /bin/sh -c 'rm -f app.cfg && printf "corrupted\n" > broken.tmp' >/dev/null
# Rewind instantly back to the checkpoint:
HOME="$DEMO_HOME" "$SANDBOX" session rewind --json --workspace "$PROJ" before-experiment | jq -e '.checkpoint.name == "before-experiment"' >/dev/null
HOME="$DEMO_HOME" "$SANDBOX" diff --workspace "$PROJ" | grep -q 'version = 2'
if HOME="$DEMO_HOME" "$SANDBOX" diff --workspace "$PROJ" | grep -q 'broken.tmp'; then
  echo "expected broken.tmp to be rewound" >&2
  exit 1
fi
HOME="$DEMO_HOME" "$SANDBOX" discard --yes --workspace "$PROJ" >/dev/null

echo "==> 3. Compound shell pipeline via poet-sandbox exec"
(
  cd "$PROJ"
  HOME="$DEMO_HOME" "$SANDBOX" exec --json -- 'printf "line1\nline2\n" | tr a-z A-Z > summary.txt && wc -l summary.txt' > "$TMP/exec.json"
)
jq -e '.exit_code == 0 and .changes.added == 1' "$TMP/exec.json" >/dev/null
patch_path=$(jq -r '.patch' "$TMP/exec.json")
[ -f "$patch_path" ]
git -C "$PROJ" apply --check "$patch_path"

echo "PASS: sandboxed-agent-runner blueprint verified"
