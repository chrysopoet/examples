# Standalone Spile Egress Guard

Demonstrates using [`spile`](https://github.com/chrysopoet/spile) standalone (with no VM or container required) to enforce default-deny egress rules and host-side secret substitution for any child process.

## What it does

1. Loads [`network.toml`](network.toml) which allows only `api.example.org` and binds `DEMO_SECRET` exclusively to that host.
2. Runs a child process under `spile run --policy network.toml --json` that:
   - Confirms the child receives `DEMO_SECRET=SPILE_PLACEHOLDER_DEMO_SECRET`, never the real secret value.
   - Attempts an outbound request to a disallowed host (`untrusted.example.invalid`) through the proxy and verifies `spile` refuses it immediately without ever contacting the upstream host, returning the exact `policy_line` that would allow it.

## Run

```sh
./run-demo.sh
```

Override the binary path if testing a local build:

```sh
SPILE_BIN=/path/to/spile ./run-demo.sh
```
