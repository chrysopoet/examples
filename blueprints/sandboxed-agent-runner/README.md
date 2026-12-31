# Sandboxed Agent Runner

> **Level 2 — Composed workflow** (`poet-sandbox`, `poet-vm`, `poet-proxy`, `poet-seal`)

Runs untrusted coding-agent commands inside a hardware-isolated `poet-sandbox` VM (powered by `poet-vm` and `poet-proxy`) with:

1. **Zero-config copy-on-write review:** writes stay isolated inside the VM layer until reviewed via `poet-sandbox diff` and explicitly applied via `poet-sandbox apply`.
2. **Signed execution receipts:** every run produces an Ed25519 + ML-DSA-65 signed receipt verified offline via `poet-sandbox receipt verify`.
3. **Bash-level checkpoint and rewind:** destructive shell mistakes (`rm`, corrupted files) are undone in ~20 ms via `poet-sandbox session checkpoint` and `poet-sandbox session rewind` without ever touching the host tree.
4. **Compound shell pipelines:** `poet-sandbox exec` runs compound commands (`&&`, `|`, `>`) offline with automatic read-only build seeds and emits a reviewable Git patch.
5. **Default-deny egress and host-side secret substitution:** [`policy.toml`](policy.toml) shows how to allow only named API hosts and bind Keychain secrets so the guest process holds only opaque placeholders.

## Run

```sh
./run-demo.sh
```

Override the binary path if testing a local build:

```sh
POET_SANDBOX_BIN=/path/to/poet-sandbox ./run-demo.sh
```
