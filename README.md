# chrysopoet-examples

Runnable blueprints showing how to compose [Chrysopoet](https://github.com/chrysopoet) local-AI Rust building blocks into sandboxed coding agents, parallel evaluation harnesses, and policy-enforced egress proxies.

Part of the [chrysopoet](https://github.com/chrysopoet) family.

Stage: public.

## Wave 1 Blueprints

| Blueprint | Building blocks | What it demonstrates |
|---|---|---|
| [`blueprints/sandboxed-agent-runner`](blueprints/sandboxed-agent-runner/README.md) | `ampoule`, `belljar`, `spile`, `touchmark` | Zero-config copy-on-write VM execution, reviewable `diff`/`apply`, bash-level `checkpoint`/`rewind`, compound shell commands (`ampoule exec`), default-deny egress policy, and signed receipt verification |
| [`blueprints/parallel-isolated-eval-runner`](blueprints/parallel-isolated-eval-runner/README.md) | `ampoule`, `belljar`, `touchmark` | Fanning out competing candidate patches concurrently from one warm VM (`ampoule swarm --writable`) into isolated CoW clones, grading each in isolation, and selecting the winner with signed per-clone receipts |
| [`blueprints/spile-egress-guard`](blueprints/spile-egress-guard/README.md) | `spile` | Using `spile` standalone as a secret-substituting egress allowlist proxy with any sandbox, container, or CI runner |

## Prerequisites

- **macOS on Apple silicon** for the `ampoule` / `belljar` VM blueprints.
- Install `ampoule` via Homebrew (`brew install chrysopoet/tap/ampoule`) or set `AMPOULE_BIN=/path/to/ampoule`.
- `jq` and `git` on `PATH`.
- Optional (for the standalone `spile` blueprint): `spile` on `PATH` or `SPILE_BIN=/path/to/spile`.

## Verify all Wave 1 blueprints

```sh
./scripts/verify-all.sh
```

Each blueprint creates a disposable project under `/tmp/`, runs completely offline against real hardware-isolated VMs, asserts every output and signed receipt, and cleans up after itself.

## Building blocks used in Wave 1

- [**ampoule**](https://github.com/chrysopoet/ampoule) — Local hardware-isolated sandbox for AI coding agents on Apple silicon.
- [**belljar**](https://github.com/chrysopoet/belljar) — No-guest-kernel Linux process VM and snapshot-image toolkit in Rust.
- [**spile**](https://github.com/chrysopoet/spile) — Secret-substituting egress allowlist proxy for sandboxes, containers, and CI runners.
- [**workroom**](https://github.com/chrysopoet/workroom) — Cross-tool project workspaces, per-product data directories, and live-process holds.
- [**sequester**](https://github.com/chrysopoet/sequester) — Cross-platform process-tree supervisor and physical memory footprint measurement.
- [**touchmark**](https://github.com/chrysopoet/touchmark) — Hash-chained Ed25519 + ML-DSA-65 signed audit records for Rust libraries.

## License

Dual-licensed under MIT or Apache-2.0. See [LICENSE-MIT](LICENSE-MIT) and [LICENSE-APACHE](LICENSE-APACHE).
