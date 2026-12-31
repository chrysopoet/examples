# Local Parallel Rollouts

> **Level 2 — Composed workflow** (`poet-eval`, `poet-filter`, `poet-budget`)

Demonstrates composing [`chrysopoet/eval`](https://github.com/chrysopoet/eval) (`poet-eval`), [`chrysopoet/filter`](https://github.com/chrysopoet/filter) (`poet-filter`), and [`chrysopoet/budget`](https://github.com/chrysopoet/budget) (`poet-budget`) to run a statistically grounded local A/B evaluation under a shared memory budget.

## What it does

1. Validates [`bench.toml`](bench.toml) with `poet-eval spec check`.
2. Runs two arms (`baseline` vs `filtered`, 6 runs each) via `poet-eval spec run` into a disposable SQLite database.
3. Each rollout (`rollout-worker.sh`) claims and releases a `poet-budget` memory permit, runs a noisy 250-line test log with one failing test block, filters it through `poet-filter filter --command "cargo test" --budget 400` in the `filtered` arm, asserts the failure block is preserved in both arms, and emits structured JSON observations (`output_chars`, `failure_kept`).
4. Runs `poet-eval compare` (two-sided Mann-Whitney U rank test) and verifies that `filtered` significantly reduces output size (`p <= 0.05`) while keeping every failure line.

## Run

```sh
./run-demo.sh
```

Override binary paths if testing local builds:

```sh
POET_EVAL_BIN=/path/to/poet-eval POET_FILTER_BIN=/path/to/poet-filter POET_BUDGET_BIN=/path/to/poet-budget ./run-demo.sh
```
