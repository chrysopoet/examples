# Local Parallel Rollouts

Demonstrates composing [`ledgerbook`](https://github.com/chrysopoet/ledgerbook), [`condenser`](https://github.com/chrysopoet/condenser), and [`damper`](https://github.com/chrysopoet/damper) to run a statistically grounded local A/B evaluation under a shared memory budget.

## What it does

1. Validates [`bench.toml`](bench.toml) with `ledgerbook spec check`.
2. Runs two arms (`baseline` vs `condensed`, 6 runs each) via `ledgerbook spec run` into a disposable SQLite database.
3. Each rollout (`rollout-worker.sh`) claims and releases a `damper` memory permit, runs a noisy 250-line test log with one failing test block, filters it through `condenser filter --command "cargo test" --budget 400 --report --json` in the `condensed` arm, asserts the failure block is preserved in both arms, and emits structured JSON observations (`output_chars`, `failure_kept`).
4. Runs `ledgerbook compare` (two-sided Mann-Whitney U rank test) and verifies that `condensed` significantly reduces output size (`p <= 0.05`) while keeping every failure line.

## Run

```sh
./run-demo.sh
```

Override binary paths if testing local builds:

```sh
LEDGERBOOK_BIN=/path/to/ledgerbook CONDENSER_BIN=/path/to/condenser DAMPER_BIN=/path/to/damper ./run-demo.sh
```
