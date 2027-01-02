# Hardware-Aware Model Launcher

> **Level 2 — Composed workflow** (`poet-fit`, `poet-fit-calc`, `poet-budget`)

Demonstrates composing [`chrysopoet/fit`](https://github.com/chrysopoet/fit) (`poet-fit`, including `poet-fit-calc`) with [`chrysopoet/budget`](https://github.com/chrysopoet/budget) (`poet-budget`) to inspect a model without loading its weights, predict RAM and KV-cache fit before starting an inference engine, and claim a crash-safe machine memory permit.

## What it does

1. Generates a small synthetic GGUF v3 model file in `/tmp` (no multi-GB download required).
2. Runs `poet-fit show --inspect --json` to read file facts (`architecture`, `trained_context`, `cache_bytes_per_token`) without loading the model.
3. Runs `poet-fit fit --engine llama.cpp --budget 8GiB --json` to pick the largest fitting context and compute the exact predicted byte total.
4. Runs `poet-fit check --budget 1MiB --explain --json` to demonstrate actionable pre-load shortfall diagnostics before starting any engine.
5. Claims a machine-wide memory permit for the predicted bytes from `poet-budget admit` (in an isolated temporary home directory), verifies the active permit in `poet-budget status --json`, and releases it cleanly via `poet-budget release`.

## Run

```sh
./run-demo.sh
```

Override binary paths if testing local builds:

```sh
POET_FIT_BIN=/path/to/poet-fit POET_BUDGET_BIN=/path/to/poet-budget ./run-demo.sh
```
