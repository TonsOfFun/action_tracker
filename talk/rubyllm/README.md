# From agent traces to Rails tests

Justin Bowen · SF Ruby · 40 slides

[Keynote](SF-Ruby.key) · [Slide PDF](SF-Ruby.pdf) · [Speaker cues](speaker-notes.md) · [Demo shortcuts](demo-shortcuts.html)

## Rehearsal

- [Full preview, 11m 17s](SF-Ruby-Preview.mp4) includes narration, the three embedded demos and one chapter per slide. [Download captions](SF-Ruby-Preview.srt).
- [Overview, 52s](Teasers/SF-Ruby-Overview.mp4) shows the six Magic Move transitions on slides 3–9. [Download captions](Teasers/SF-Ruby-Overview.srt).

The narration uses Justin Bowen’s Apple Personal Voice. Download the movies for playback if GitHub displays a file size notice.

## Presenter guide

In Keynote, choose **View → Show Presenter Notes**. Start on slide 3 and click once to zoom into a thumbnail, then again to return. The close-ups appear on slides 4, 6 and 8. The next click from slide 9 opens the chart.

The 10-second demos play offline on slides 13, 28 and 35. The local links require the two rehearsal servers on the presentation Mac.

| Slides | Focus | Key point | Shortcuts |
| --- | --- | --- | --- |
| 1–2 | Set the baseline | 19 open issues. Introduce the request to assign #5 to Hana and make it urgent. | [Action Tracker](https://github.com/TonsOfFun/action_tracker) |
| 3–9 | Overview | Click in and back out for each card. Traces on 4, Evals on 6, AI Feature Explorer on 8. | [Watch the zooms](Teasers/SF-Ruby-Overview.mp4) |
| 10–11 | Count the bars | Let the room count first. Reveal 17 of 19. Save the corrected chart for slide 36. |  |
| 12–13 | Traces | One issue lookup, three searches, no update. Return to slide 14. | [Issue #5 trace](http://127.0.0.1:19457/activeagents/traces?trace=21098a46-e0c4-4c56-bb80-02a18727aaf2) |
| 16–21 | Trace setup | Short on time? Jump from 16 to 21. Match the trace IDs at both ends. | [RubyLLM source](https://github.com/crmne/ruby_llm/blob/v2.2.3/lib/ruby_llm/open_telemetry.rb) |
| 24–26 | Fix the query | Issues #19 and #21 lack a component. Group in SQL to get all 19 in one call. |  |
| 27–28 | Evals | Show the missing update_issue tool. Return to slide 29. | [Failed assignment](http://127.0.0.1:19457/activeagents/evaluations/2/runs/1/results/2) |
| 30–33 | Test the chart | The middle column totals 19 but swaps a count. Expect 4 auth and 2 billing. |  |
| 34–35 | AI Feature Explorer | Five browser steps led to seven proposed tests. Find the assignment request. Return to 36. | [Proposals](http://127.0.0.1:19457/activeagents/explorations/2) · [Replay](http://127.0.0.1:19457/activeagents/replay/2) |
| 36 | Live chart | Open Checkout for five issues. Inspect run #8 and select Conversation. Return to 37. | [Chart](http://127.0.0.1:19456/dashboard) · [Checkout](http://127.0.0.1:19456/dashboard?checkout=1) · [Chart trace](http://127.0.0.1:19456/activeagents/traces?trace=ab31de6d-542f-4a91-b3af-599d4186b7be) · [List trace](http://127.0.0.1:19456/activeagents/traces?trace=cb769bd4-f3ce-4101-bee4-73ece4869fa4) |
| 37–40 | Close | The blank-component filter is proposed. Thank contributors and partners. Leave the QR up for questions. | [ActiveAgents](https://activeagents.ai/) |

## Earlier rehearsal

[Long-form TTS notes](rehearsal/SF-Ruby-TTS-notes.md) retain the 34-slide rehearsal timing.

The [browser slides](slides.html), [narrated rehearsal](rehearsal/SF-Ruby.mp4), [captions](rehearsal/SF-Ruby.srt) and [browser script](rehearsal/browser-notes.md) preserve the earlier walkthrough. The [closing prompt](ActiveAgents-evals-prompt.txt) and [QR codes](assets/) are available separately.

## Demo

The [Rails and RubyLLM example](demo/README.md) isolates the counting bug from the [original app](../../README.md). Run the example from its own directory with its own Gemfile. The local test uses real SQL, RubyLLM tools, OpenTelemetry export and the ActiveAgents decoder with scripted model responses. No API key is needed for local replay.

The first replay counts 17 of 19 issues. The grouped query recovers both issues without a component. A third example swaps one count between auth and billing, so the total is correct while the chart is still wrong. Cost and latency figures in the talk refer to the earlier Action Tracker runs.

[Feature discovery](Discovery-demo.html) is a separate offline prototype. The explorer and coding agent steps are simulated.
