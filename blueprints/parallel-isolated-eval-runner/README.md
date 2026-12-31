# Parallel Isolated Eval Runner

> **Level 3 — Advanced & weird experiments** (`poet-sandbox`, `poet-vm`, `poet-seal`)

Fans out competing candidate patches concurrently from a single warm `poet-sandbox` VM world using `poet-sandbox swarm --writable`. Each candidate runs in its own copy-on-write clone with hardware isolation and a signed receipt; the host project stays untouched while candidates are graded and compared.

## What it does

1. Prepares a repository with a buggy function (`calc.sh`) and a unit test (`test.sh`).
2. Warms one Linux shell inside a `poet-vm` process VM and forks **4 concurrent isolated clones** via `poet-sandbox swarm --writable`:
   - Candidate 1: wrong fix (`+ 1`) — fails tests
   - Candidate 2: wrong fix (`- 1`) — fails tests
   - Candidate 3: winning fix (`* 2`) — passes tests
   - Candidate 4: broken command — exits non-zero
3. Grades all 4 clone results from the JSON output, confirms each clone carries a signed receipt and isolated changeset, and selects Candidate 3 as the winner without modifying the host working tree.

## Run

```sh
./run-eval.sh
```

Override the binary path if testing a local build:

```sh
POET_SANDBOX_BIN=/path/to/poet-sandbox ./run-eval.sh
```
