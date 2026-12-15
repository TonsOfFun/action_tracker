# SF Ruby speaker notes

[Keynote](SF-Ruby.key) · [Slide guide](README.md) · [Long-form rehearsal notes](rehearsal/SF-Ruby-TTS-notes.md)

## 1. From agent traces to Rails tests

- One wrong answer → one repeatable Rails test.
- What would convince you the fix worked?

## 2. 19 open issues

- Action Tracker · Rails + RubyLLM
- Baseline of 19 open issues.

## 3. The three views

- Issue #5 → assign Hana, mark urgent.
- Tool calls · outcome · next test case

## 4. What would you test?

- Ask what they’d test. Wait for a suggestion.
- Let the room count the bars.

## 5. Two missing issues

- 5 + 4 + (4 × 2) = 17.
- Where did the other two go?

## 6. Traces

- Back to #5. Which tool could change the issue?
- Watch for update_issue.

## 7. Trace preview

- Play with sound · 10 seconds
- One lookup, three searches, no update. Still unassigned.

## 8. Follow one question

- Rebuild the chart example in RubyLLM.
- Rails controls which issues the user can see.

## 9. One component per call

- One required component name per call.
- Who supplies the complete list?

## 10. Existing trace exporter

- Existing OpenTelemetry setup → enable RubyLLM.
- Short on time? Jump to slide 15.

## 11. First OpenTelemetry setup

- Fresh app · configure the SDK once.
- OTLP sends spans under service name tracker.

## 12. Telemetry destination

- Point out the full trace path for each deployment.
- Today’s receiver runs locally.

## 13. Workspace access

- Workspace key in secrets · keep it off screen.
- Restart Rails and workers.

## 14. Keep a turn together

- One parent span per turn.
- Reuse the Rails request span or wrap the script.

## 15. Match trace IDs

- Match the trace IDs. Eight spans arrived.
- Local receiver · scripted replies.

## 16. RubyLLM spans

- Two model calls, six counts.
- Which six names? Check the arguments.

## 17. Content capture

- Content capture off by default.
- Inspect arguments only on scrubbed demo data.

## 18. The two missing issues

- Reveal #19 and #21. Both lack a component.
- Six correct counts still missed two issues.

## 19. Group in SQL

- Let SQL find the groups, including NULL.
- Keep the same authorized scope.

## 20. One complete breakdown

- Six tool calls → one. All 19 accounted for.
- Fixed report? Rails can run this query directly.

## 21. Evals

- Back to #5. What would prove the assignment happened?
- The eval expects update_issue.

## 22. Eval preview

- Play with sound · 10 seconds
- Missing tool. The agent could only read issues.

## 23. Test the query

- Four fixtures → three open, two uncategorized.
- Assert exact counts without a model.

## 24. Check each bar

- Pause on the middle column. Still 19.
- Expected 4 auth, 2 billing. Chart shows 3 each.

## 25. Replay the original question

- Replay the question. Check every label and count.
- Ignore row order. Keep duplicates visible.

## 26. Earlier results

- Earlier Action Tracker build · three tries per row.
- Sonnet 17 → 19 · Haiku no chart → 19.

## 27. Rehearsal cost

- Four replays ≈ 23¢ including judging.
- Failed chart ≈ 5¢. Check correctness first.

## 28. AI Feature Explorer

- Where did the assignment test come from?
- The sidecar explored the app through a browser.

## 29. Discovery preview

- Play with sound · 10 seconds
- Five browser steps → seven proposed tests. Spot #5.

## 30. Live chart and checkout

- Ask where they’d click. Pause.
- Demo Checkout → five issues → run #8 → Conversation.
- Return to slide 31.

## 31. Proposed filter

- Checkout works today. “No component” is the proposed filter.
- System test → exactly #19 and #21.

## 32. Contributors

- Thank all-time contributors. Pause for names.
- Alex, Andy and J · 41 commits in 30 days.

## 33. Enterprise partners

- Thank both partner teams.
- Combinaut.com / Sparkle · ScaleLabs.Dev / OpenRangeDevs

## 34. Closing prompt

- Ask for one answer they had to double-check.
- Replay on test data · compare expected and actual.
- Leave QR up for questions.
