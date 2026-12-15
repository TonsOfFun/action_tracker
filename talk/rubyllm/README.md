# From RubyLLM traces to Rails tests

Justin Bowen · SF Ruby · 23 slides · 9m 21s recorded rehearsal

Open [SF-Ruby.key](SF-Ruby.key) in Apple Keynote to edit the slides and presenter notes. From the repository root on a Mac, run `open -a Keynote talk/rubyllm/SF-Ruby.key`. In Keynote, choose **View → Show Presenter Notes**, then **Play → Rehearse Slideshow**.

## Presentation files

- [Keynote](SF-Ruby.key) includes the script, cues and timings. Use Edit Chart Data on slides 2 and 21. Slides 17 and 19 use Keynote tables. The QR images are embedded.
- [Browser slides](slides.html) run offline. Download the file and open it locally. Use the arrows to advance and N for notes. The browser version includes the endpoint switch, chart replay controls, drill-down and copyable closing prompt.
- [Speaker notes](speaker-notes.md) follow the [narrated browser rehearsal](rehearsal/SF-Ruby.mp4). [Captions](rehearsal/SF-Ruby.srt) are also available separately. The Keynote version presents the interactive comparisons side by side.
- [Closing prompt](ActiveAgents-evals-prompt.txt) and [QR codes](assets/) are reusable separately. The demo code points to the original Action Tracker repository and the closing code opens ActiveAgents.ai.

## Demo

The [Rails and RubyLLM example](demo/README.md) isolates the counting bug from the [original app](../../README.md). Run the example from its own directory with its own Gemfile. The local test uses real SQL, RubyLLM tools, OpenTelemetry export and the ActiveAgents decoder with scripted model responses. No API key is needed for local replay.

The first replay counts 17 of 19 issues. The grouped query recovers both issues without a component. A third example swaps one count between auth and billing, so the total is correct while the chart is still wrong. Cost and latency figures in the talk refer to the earlier Action Tracker runs.

[Feature discovery](Discovery-demo.html) is a separate offline prototype. The explorer and coding agent steps are simulated.

## Editing on a Mac

Check both charts, both comparison tables, code wrapping and presenter notes in Apple Keynote before presenting. The deck was generated on Linux. Other viewers may omit native Keynote charts. Save Keynote edits directly in this file. The HTML and rehearsal are separate snapshots. The original [talk build](../README.md) only rebuilds the earlier walkthrough.
