# Sandboxed Agent Runner

Runs untrusted coding-agent commands inside a hardware-isolated `ampoule` VM (powered by `belljar` and `spile`) with:

1. **Zero-config copy-on-write review:** writes stay isolated inside the VM layer until reviewed via `ampoule diff` and explicitly applied via `ampoule apply`.
2. **Signed execution receipts:** every run produces an Ed25519 + ML-DSA-65 signed receipt verified offline via `ampoule receipt verify`.
3. **Bash-level checkpoint and rewind:** destructive shell mistakes (`rm`, corrupted files) are undone in ~20 ms via `ampoule session checkpoint` and `ampoule session rewind` without ever touching the host tree.
4. **Compound shell pipelines:** `ampoule exec` runs compound commands (`&&`, `|`, `>`) offline with automatic read-only build seeds and emits a reviewable Git patch.
5. **Default-deny egress and host-side secret substitution:** [`policy.toml`](policy.toml) shows how to allow only named API hosts and bind Keychain secrets so the guest process holds only opaque placeholders.

## Run

```sh
./run-demo.sh
```

Override the binary path if testing a local build:

```sh
AMPOULE_BIN=/path/to/ampoule ./run-demo.sh
```
