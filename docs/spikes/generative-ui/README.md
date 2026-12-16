# Generative UI finale rehearsal

**Show the 25-second recording after slide 24, “Improve it, open the PR.”** Use it in place of the optional cheaper-model rerun, before the recap. Allow about 40 seconds with narration. The three successful live sequences took 28–31 seconds of model and browser time alone.

## Stage cue

1. Ask “Chart open issues by component, including those with no component. Add a choice button labeled 'Show open checkout issues'.”
2. Point to the tracker’s **19 open issues**, then the two in **No component**. The badge is a Rails query. The bars come from the agent calling `count_issues_by` and passing blocks to Active Agent’s `render_ui`.
3. Click **Show open checkout issues**. The generated button sends the next message in the same conversation. Five linked issues appear.
4. Open **Inspect trace** on the chart turn and choose **Conversation**. The mounted dashboard draws the same call as a vertical chart and a choice. “We can test what the user saw against the backlog.”

The local clip is `tmp/triage-finale.mp4`. It uses the first successful browser session, shortens both waits and holds actual frames of the chart, table and native trace. Raw video, screenshots and logs are gitignored.

## Real runs on December 10

Fresh browser sessions used the seeded 24-issue backlog, released activeagent/actionagent 1.10.0 and the framework’s signed-in Codex provider. Timings run from a browser click to the rendered answer. The CLI reported its provider as `codex/local` without a pinned model revision.

| Chart / follow-up run | Chart and button | Click to table | Combined |
| --- | ---: | ---: | ---: |
| 8 / 9 | 13.3 s | 16.6 s | 29.9 s |
| 10 / 11 | 12.0 s | 18.8 s | 30.8 s |
| 12 / 13 | 12.5 s | 15.9 s | 28.4 s |

The Rails suite also passed with 20 tests and 79 assertions. All three charts matched SQL group by group. Checkout had 5, auth had 4, and API, billing, notifications, search and the empty component had 2 each. Each click produced exactly #1, #2, #16, #17 and #18. Each chart used two tool calls and each drill-down used three. In Chrome, **Traces → Conversation** rendered all three chart/choice pairs and all three tables with the engine’s own components.

**The native runner has a limit in 1.10.0.** I sent the same prompt from **Run Agents**. Its trace recorded two blocks, but the composer displayed the tool receipt and prose with zero interactive blocks. Reopening a saved tracker conversation there also yielded zero. Use the tracker for the click and the trace for native component inspection.

**Local Qwen was unreliable.** A Qwen3 4B pilot hit its 4,000-output-token cap after 138 seconds without a tool call. Qwen3 8B with four read-only capabilities and a 1,024-token cap also returned empty turns in 51.0–65.3 seconds across three trials. With thinking disabled, three further trials took 7.9–9.7 seconds. One requested a chart with mismatched row keys, two produced no visible answer, and none supplied the button. The tracker now identifies empty turns and malformed chart data. The saved-run check rejected the malformed chart even though the agent run had completed.

## Reproduce

Use this branch in a separate development checkout with its own SQLite database. It includes the grouped counting tool and test from `count-issues-by`; start parts 1–3 on the original runbook branch so their missing-tool scenario still works.

```sh
bundle install
bin/rails db:prepare
export TRACKER_CODEX_LOGIN=1 TRACKER_AGENT=finale-codex
bin/rails runner script/prepare_triage_finale.rb
bin/rails server
```

The setup uses a local ChatGPT CLI login and a separate read-only agent. Open `/dashboard`, send the editable starter prompt and click the returned choice. Use **New chat** between attempts. To check saved runs against the same fictional backlog, substitute the IDs shown under the two replies.

```sh
bin/rails runner script/check_triage_dashboard.rb 8 9
bin/rails test
```

The check exits nonzero for missing UI, a missing group, an incorrect count, a missing button or a wrong set of checkout issues. Keep the database at its run-time state for this comparison. For the separate part 3 evaluation suite, reset with `bin/rails tracker:reset` before each replay.

## Scope and live risks

The branch is `codex/generative-ui-finale`, based on `TonsOfFun/action_tracker` main at `2f20de6`. [Pull request #1](https://github.com/TonsOfFun/action_tracker/pull/1) tracks the spike for the December 15 SF Ruby talk. There is no separate GitHub issue or milestone.

A stale CLI login, venue network delay, model drift or a changed backlog can interrupt the live sequence. OpenRouter and Anthropic were unverified for this prompt. The local Qwen trials incurred no provider charge. The seven signed-in Codex turns used no API key and the dashboard estimated about $0.35 in model usage. The account’s actual attributable charge was unavailable. This spike checked recorded UI against SQL without a judge. It did not exercise the part 3 judge fix, sandbox, coding session or PR publication.
