![examples — Start small with working examples.](docs/banner.png)

# Chrysopoet Examples

Runnable blueprints showing how to use and compose [Chrysopoet](https://github.com/chrysopoet) local-AI building blocks (`poet-*` / `poet <verb>`), organized from your first five minutes to advanced multi-block harnesses.

Part of the [chrysopoet](https://github.com/chrysopoet) family.

Stage: public.

## Start here: choose your level

### Level 1 — First 5 minutes (one block, zero config)

Install the starter bundle once on macOS (Apple silicon):

```sh
brew install chrysopoet/tap/poet
```

Then try any single building block immediately:

```sh
# 1. Run any untrusted command in an offline copy-on-write VM, then diff & apply
poet sandbox run -- sh -c 'echo hello > note.txt' && poet sandbox diff

# 2. Cut noisy test output to the failures
cargo test 2>&1 | poet filter filter --command "cargo test"

# 3. Check if a GGUF/MLX model fits your RAM before loading it
poet fit check model.gguf --context 4k

# 4. Compare two commands with a statistical verdict
poet eval quick 'sleep 0.05' 'sleep 0.02'

# 5. Run a command with an outbound allowlist proxy
poet proxy run --allow api.example.org -- curl -s https://api.example.org
```

Or run the standalone egress blueprint:

| Blueprint | Building block | What it demonstrates |
|---|---|---|
| [`blueprints/proxy-egress-guard`](blueprints/proxy-egress-guard/README.md) | `poet-proxy` | Standalone secret-substituting egress allowlist proxy with any sandbox, container, or CI runner |

### Level 2 — Composed workflows (2–3 blocks)

| Blueprint | Building blocks | What it demonstrates |
|---|---|---|
| [`blueprints/sandboxed-agent-runner`](blueprints/sandboxed-agent-runner/README.md) | `poet-sandbox`, `poet-vm`, `poet-proxy`, `poet-seal` | Zero-config copy-on-write VM execution, reviewable `diff`/`apply`, bash-level `checkpoint`/`rewind`, compound shell commands (`poet-sandbox exec`), default-deny egress policy, and signed receipt verification |
| [`blueprints/hardware-aware-model-launcher`](blueprints/hardware-aware-model-launcher/README.md) | `poet-fit`, `poet-fit-calc`, `poet-budget` | Inspecting GGUF headers without loading weights, predicting RAM and KV-cache fit before engine start, explaining shortfalls on tight budgets, and gating admission with crash-safe memory permits |
| [`blueprints/local-parallel-rollouts`](blueprints/local-parallel-rollouts/README.md) | `poet-eval`, `poet-filter`, `poet-budget` | Running a 2-arm A/B evaluation under a shared memory budget, cutting noisy test logs while preserving every failure line, and verifying the two-sided Mann-Whitney U verdict |

### Level 3 — Advanced & weird experiments (swarms, custom harnesses, Rust crates)

| Blueprint | Building blocks | What it demonstrates |
|---|---|---|
| [`blueprints/parallel-isolated-eval-runner`](blueprints/parallel-isolated-eval-runner/README.md) | `poet-sandbox`, `poet-vm`, `poet-seal` | Fanning out competing candidate patches concurrently from one warm VM (`poet-sandbox swarm --writable`) into isolated CoW clones, grading each in isolation, and selecting the winner with signed per-clone receipts |

Want to go even deeper? Compose the Rust library crates directly:
- [`chrysopoet/vm`](https://github.com/chrysopoet/vm) (`poet-vm`) — embed a kernel-less Linux process VM in your own Rust harness.
- [`chrysopoet/workspace`](https://github.com/chrysopoet/workspace) (`poet-workspace`) — cross-tool project workspaces and live-process holds.
- [`chrysopoet/proc`](https://github.com/chrysopoet/proc) (`poet-proc`) — cross-platform process-tree supervisor and physical memory footprint measurement.
- [`chrysopoet/seal`](https://github.com/chrysopoet/seal) (`poet-seal`) — hash-chained Ed25519 + ML-DSA-65 signed audit records.

## Prerequisites

- **macOS on Apple silicon** for the `poet-sandbox` / `poet-vm` VM blueprints.
- Install the starter bundle via Homebrew (`brew install chrysopoet/tap/poet`, plus `brew install chrysopoet/tap/poet-budget` for the budget-gated blueprints) or point `POET_SANDBOX_BIN`, `POET_PROXY_BIN`, `POET_FIT_BIN`, `POET_EVAL_BIN`, `POET_FILTER_BIN`, and `POET_BUDGET_BIN` at local builds.
- `jq`, `git`, `python3`, and `curl` on `PATH`.

## Verify all blueprints

```sh
./scripts/verify-all.sh
```

Each blueprint creates a disposable project under `/tmp/`, runs completely offline against real binaries and hardware-isolated VMs, asserts every output and signed receipt, and cleans up after itself.

## Building blocks reference

### Start here (Ring 1)
- [**chrysopoet/poet**](https://github.com/chrysopoet/poet) (`poet`) — Thin front-door dispatcher (`poet <verb>`).
- [**chrysopoet/sandbox**](https://github.com/chrysopoet/sandbox) (`poet-sandbox`) — Local hardware-isolated sandbox for AI coding agents on Apple silicon.
- [**chrysopoet/filter**](https://github.com/chrysopoet/filter) (`poet-filter`) — Deterministic pipe filter that cuts command output noise while keeping every error, panic, and traceback within a character budget.
- [**chrysopoet/fit**](https://github.com/chrysopoet/fit) (`poet-fit`) — Model facts and pre-load RAM/KV-cache fit (`poet-fit-calc`) for GGUF and MLX models.
- [**chrysopoet/eval**](https://github.com/chrysopoet/eval) (`poet-eval`) — Statistical benchmark and eval runner for commands and local AI models.
- [**chrysopoet/proxy**](https://github.com/chrysopoet/proxy) (`poet-proxy`) — Secret-substituting egress allowlist proxy for sandboxes, containers, and CI runners.

### Go deeper (Ring 2 & Ring 3)
- [**chrysopoet/budget**](https://github.com/chrysopoet/budget) (`poet-budget`) — Machine-wide memory and disk admission budget with crash-safe lock permits and priority eviction hints.
- [**chrysopoet/vm**](https://github.com/chrysopoet/vm) (`poet-vm`) — No-guest-kernel Linux process VM and snapshot-image toolkit in Rust.
- [**chrysopoet/workspace**](https://github.com/chrysopoet/workspace) (`poet-workspace`) — Cross-tool project workspaces, per-product data directories, and live-process holds.
- [**chrysopoet/proc**](https://github.com/chrysopoet/proc) (`poet-proc`) — Cross-platform process-tree supervisor and physical memory footprint measurement.
- [**chrysopoet/seal**](https://github.com/chrysopoet/seal) (`poet-seal`) — Hash-chained Ed25519 + ML-DSA-65 signed audit records for Rust libraries.

## License

Dual-licensed under MIT or Apache-2.0. See [LICENSE-MIT](LICENSE-MIT) and [LICENSE-APACHE](LICENSE-APACHE).
