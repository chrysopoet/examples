# Hardware-Aware Model Launcher

> **Level 2 — Composed workflow** (`poet-fit`, `poet-fit-calc`, `order`)

Demonstrates composing [`chrysopoet/fit`](https://github.com/chrysopoet/fit) (`poet-fit`, including `poet-fit-calc`) with [`ordinith/order`](https://github.com/ordinith/order) (`order budget`) to inspect a model without loading its weights, predict RAM and KV-cache fit before starting an inference engine, and claim a crash-safe machine memory permit.

## What it does

1. Generates a small synthetic GGUF v3 model file in `/tmp` (no multi-GB download required).
2. Runs `poet-fit show --inspect --json` to read file facts (`architecture`, `trained_context`, `cache_bytes_per_token`) without loading the model.
3. Runs `poet-fit fit --engine llama.cpp --budget 8GiB --json` to pick the largest fitting context and compute the exact predicted byte total.
4. Runs `poet-fit check --budget 1MiB --explain --json` to demonstrate actionable pre-load shortfall diagnostics before starting any engine.
5. Claims a machine-wide memory permit for the predicted bytes from `order budget admit` (in an isolated temporary home directory), verifies the active permit in `order budget status --json`, and releases it cleanly via `order budget release`.

## Run

```sh
./run-demo.sh
```

Override binary paths if testing local builds:

```sh
POET_FIT_BIN=/path/to/poet-fit ORDER_BIN=/path/to/order ./run-demo.sh
```
