# Laravel Rust at SF Ruby, December 15

[Pull request #2](https://github.com/TonsOfFun/action_tracker/pull/2) compares `spike/otlp-ingest` with `main`.

**Show a 45-second recording in place of the optional Run Agents step at the end of Part 2.** Use the gift-card crash the audience has already seen. A Laravel Rust app asks a local model which component owns it. Open that request in the Rails dashboard, then check its recorded answer against the component on issue #1. Part 3 can pick up with the audience already knowing where an expectation comes from.

## What ran

The branch `spike/otlp-ingest` adds a small Laravel Rust 0.3.0 console program and a Rails runner check. The program boots Laravel, uses its HTTP client to call Ollama and flushes its built-in OTLP exporter to the mounted dashboard. The normal mode wraps the operation and model call in GenAI spans. The control, `--http-only`, makes the same call with ordinary tracing. Both use the real model with a 24-token output cap.

Six alternating runs on December 10 used Action Tracker at `2f20de6`, activeagent/actionagent 1.10.0, activeagents-telemetry 0.4.0 and an M1 Pro. Ollama served `llama3.2:latest` locally (manifest `a80c4f17acd5`). Model credit spent was $0. I chose a 30-minute box.

| Export | Producer wall times in seconds, in run order | HTTP responses | Matching stored trace IDs |
| --- | --- | --- | --- |
| GenAI spans plus HTTP | 3.284 cold, 0.061, 0.062 | 3 × 200 | 3 of 3 |
| Ordinary spans only | 0.067, 0.065, 0.057 | 3 × 200 | 0 of 3 |

All six answers were `auth`. Each GenAI trace showed an agent root, one model call and 55 input / 2 output tokens. For each ID, the dashboard's console page rendered `IssueTriage` and its trace API returned the model name. The checker reads the dashboard's reconstructed user message, finds that title in the seeded backlog, and compares the recorded assistant reply (outer whitespace trimmed) to the issue's component. It takes its expected value from Rails. All three checks exited 1 in 2.14–2.15 seconds:

```text
FAIL issue #1 expected="checkout" actual="auth"
```

## Reproduce from the repository root

Use a seeded disposable Action Tracker checkout, its locked bundle, a Rust toolchain compatible with Laravel Rust (tested on 1.100.1), and Ollama with the model installed. With Ollama listening on its usual local port, prepare the receiver in one terminal:

```sh
export RAILS_ENV=test
bin/rails db:prepare
bin/rails tracker:reset
bin/rails server -b 127.0.0.1 -p 19436
```

In a second terminal, build once before presenting. The per-signal setting takes the complete mounted URL.

```sh
export OTEL_SERVICE_NAME=laravel-issue-triage
export OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=http://127.0.0.1:19436/activeagents/api/otlp/v1/traces
export CARGO_TARGET_DIR="$PWD/tmp/target"
cargo build --locked --manifest-path spikes/laravel-rust/Cargo.toml
tmp/target/debug/tracker-trace
```

Copy the printed trace ID into the check. For a different local Ollama port set `OLLAMA_CHAT_URL` to its full `/api/chat` URL. To reproduce the control, run the same binary with `--http-only` and look up that ID separately.

```sh
RAILS_ENV=test bin/rails runner spikes/laravel-rust/check.rb TRACE_ID
```

## On stage

Allow 10 seconds for the question and answer, 20 for the stored model span, and 15 for the failed expectation. This is a narration estimate. The first model load and a cold Rust build can stall a live demo. An ordinary HTTP export can succeed while the dashboard stays empty, and another model revision may correctly answer `checkout`. A recording preserves the observed failure.

The proof covers the local mounted receiver and a command-line check on a recorded answer. The existing Part 3 task selects dashboard agent runs with a chat context ID, so sending OTLP alone does not enroll the Rust call in *Real conversations*. Native replay of the Rust application, hosted workspace ingestion, browser interaction timing and a timed recording remain unverified. No judge, sandbox or draft PR was needed.

[Laravel Rust tracing](https://github.com/laravel/rust-framework/blob/v0.3.0/docs/tracing.md) · [Action Agent 1.10.0 OTLP ingest tests](https://github.com/activeagents/activeagent/blob/v1.10.0/actionagent/test/otlp_ingest_test.rb)
