# Hardware-Aware Model Launcher

Demonstrates composing [`recipebook`](https://github.com/chrysopoet/recipebook) (including [`recipebook-fit`](https://github.com/chrysopoet/recipebook/tree/main/crates/recipebook-fit)) with [`damper`](https://github.com/chrysopoet/damper) to inspect a model without loading its weights, predict RAM and KV-cache fit before starting an inference engine, and claim a crash-safe machine memory permit.

## What it does

1. Generates a small synthetic GGUF v3 model file in `/tmp` (no multi-GB download required).
2. Runs `recipebook show --inspect --json` to read file facts (`architecture`, `trained_context`, `cache_bytes_per_token`) without loading the model.
3. Runs `recipebook fit --engine llama.cpp --budget 8GiB --json` to pick the largest fitting context and compute the exact predicted byte total.
4. Runs `recipebook check --budget 1MiB --explain --json` to demonstrate actionable pre-load shortfall diagnostics before starting any engine.
5. Claims a machine-wide memory permit for the predicted bytes from `damper admit` (in an isolated temporary home directory), verifies the active permit in `damper list --json`, and releases it cleanly via `damper release`.

## Run

```sh
./run-demo.sh
```

Override binary paths if testing local builds:

```sh
RECIPEBOOK_BIN=/path/to/recipebook DAMPER_BIN=/path/to/damper ./run-demo.sh
```
