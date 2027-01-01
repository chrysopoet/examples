# shellcheck shell=sh
# Shared isolated HOME, toolchain symlink, and Keychain receipt-key cleanup
# helper sourced by poet-sandbox blueprints.

sandbox_cleanup() {
  if [ -f "${SANDBOX_DEMO_HOME:-}/.chrysopoet/poet-sandbox/store-id" ]; then
    sid=$(cat "$SANDBOX_DEMO_HOME/.chrysopoet/poet-sandbox/store-id")
    security delete-generic-password -s poet-sandbox -a "${sid}/receipt-key-rfc10073" >/dev/null 2>&1 || true
  fi
  if [ -n "${SANDBOX_TMP_DIR:-}" ]; then
    rm -rf "$SANDBOX_TMP_DIR"
  fi
}

sandbox_prepare_home() {
  SANDBOX_DEMO_HOME="$1"
  SANDBOX_TMP_DIR="$2"
  trap sandbox_cleanup EXIT

  mkdir -p "$SANDBOX_DEMO_HOME/.chrysopoet/poet-sandbox"
  if [ -d "$HOME/.chrysopoet/poet-sandbox/toolchains" ]; then
    ln -s "$HOME/.chrysopoet/poet-sandbox/toolchains" "$SANDBOX_DEMO_HOME/.chrysopoet/poet-sandbox/toolchains"
  fi
}
