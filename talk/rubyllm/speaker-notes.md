# SF Ruby speaker notes

[Keynote](SF-Ruby.key) · [Presenter guide](README.md) · [Narrated preview](SF-Ruby-Preview.mp4)

## 1. Opening

- One wrong answer → one repeatable Rails test.
- What would convince you the fix worked?

## 2. 19 issues in Action Tracker

- Action Tracker · Rails + RubyLLM
- Baseline of 19 open issues.

## 3. Three questions for issue 5

- Assign #5 to Hana and mark urgent.
- How do we know it happened? Click for Traces.

## 4. Traces • Tool calls

- One issue lookup, three searches for Hana.
- No update. Click back to the overview.

## 5. Back to the overview

- What would count as success? Click for Evals.

## 6. Evals • The missing tool

- Read-only tools. No update_issue.
- Still unassigned, still medium. Click back.

## 7. Back to the overview

- Where did this test come from? Click for AI Feature Explorer.

## 8. AI Feature Explorer • Proposed tests

- Five browser steps → seven proposals.
- Replay exposed the gap. Click back.

## 9. Back to the overview

- What can go wrong with a read-only question?
- Next up, count the chart.

## 10. What would you test?

- Ask what they’d test. Wait for a suggestion.
- Let the room count the bars.

## 11. 17 of 19

- 5 + 4 + (4 × 2) = 17.
- Where did the other two go?

## 12. Traces

- Back to #5. Which tool could change the issue?
- Watch for update_issue.

## 13. Traces demo

- Play with sound · 10 seconds
- One lookup, three searches, no update. Still unassigned.

## 14. One question through Rails

- Rebuild the chart example in RubyLLM.
- Rails controls which issues the user can see.

## 15. A single component

- One required component name per call.
- Who supplies the complete list?

## 16. Instrument RubyLLM

- Existing OpenTelemetry setup → enable RubyLLM.
- Short on time? Jump to slide 21.

## 17. OpenTelemetry setup

- Fresh app · configure the SDK once.
- OTLP sends spans under service name tracker.

## 18. Export endpoint

- Point out the full trace path for each deployment.
- Today’s receiver runs locally.

## 19. Workspace access

- Workspace key in secrets · keep it off screen.
- Restart Rails and workers.

## 20. Trace context

- One parent span per turn.
- Reuse the Rails request span or wrap the script.

## 21. Match the trace IDs

- Match the trace IDs. Eight spans arrived.
- Local receiver · scripted replies.

## 22. Six tool calls

- Two model calls, six counts.
- Which six names? Check the arguments.

## 23. Content capture

- Content capture off by default.
- Inspect arguments only on scrubbed demo data.

## 24. Two uncategorized issues

- Reveal #19 and #21. Both lack a component.
- Six correct counts still missed two issues.

## 25. SQL grouping

- Let SQL find the groups, including NULL.
- Keep the same authorized scope.

## 26. One complete result

- Six tool calls → one. All 19 accounted for.
- Fixed report? Rails can run this query directly.

## 27. Evals

- Back to #5. What would prove the assignment happened?
- The eval expects update_issue.

## 28. Evals demo

- Play with sound · 10 seconds
- Missing tool. The agent could only read issues.

## 29. Test the query

- Four fixtures → three open, two uncategorized.
- Assert exact counts without a model.

## 30. Check each bar

- Pause on the middle column. Still 19.
- Expected 4 auth, 2 billing. Chart shows 3 each.

## 31. Replay the question

- Replay the question. Check every label and count.
- Ignore row order. Keep duplicates visible.

## 32. Earlier results

- Earlier Action Tracker build · three tries per row.
- Sonnet 17 → 19 · Haiku no chart → 19.

## 33. Evaluation cost

- Four replays ≈ 23¢ including judging.
- Failed chart ≈ 5¢. Check correctness first.

## 34. AI Feature Explorer

- Where did the assignment test come from?
- The sidecar explored the app through a browser.

## 35. Feature Explorer demo

- Play with sound · 10 seconds
- Five browser steps → seven proposed tests. Spot #5.

## 36. The corrected chart

- Ask where they’d click. Pause.
- Demo Checkout → five issues → run #8 → Conversation.
- Return to slide 37.

## 37. The proposed filter

- Checkout works today. “No component” is the proposed filter.
- System test → exactly #19 and #21.

## 38. Contributors

- Thank all-time contributors. Pause for names.
- Alex, Andy and J · 41 commits in 30 days.

## 39. Partners

- Thank both partner teams.
- Combinaut.com / Sparkle · ScaleLabs.Dev / OpenRangeDevs

## 40. Closing prompt

- Ask for one answer they had to double-check.
- Replay on test data · compare expected and actual.
- Leave QR up for questions.
