# SF Ruby rehearsal notes

Original narration and production cues from the 34-slide deck before the presenter pass. The timecodes and navigation instructions below refer to an earlier cut. Slides 1–2 and 4–5 share narration in that cut. Read each pair once for a voice review.

## Demo links

- [Trace](http://127.0.0.1:19457/activeagents/traces?trace=21098a46-e0c4-4c56-bb80-02a18727aaf2) · [Eval result](http://127.0.0.1:19457/activeagents/evaluations/2/runs/1/results/2) · [Feature Explorer](http://127.0.0.1:19457/activeagents/explorations/2)
- [Chart](http://127.0.0.1:19456/dashboard) · [Checkout issues](http://127.0.0.1:19456/dashboard?checkout=1) · [Chart trace](http://127.0.0.1:19456/activeagents/traces?trace=ab31de6d-542f-4a91-b3af-599d4186b7be) · [Checkout trace](http://127.0.0.1:19456/activeagents/traces?trace=cb769bd4-f3ce-4101-bee4-73ece4869fa4)
- [Action Tracker source](https://github.com/TonsOfFun/action_tracker) · [ActiveAgents](https://activeagents.ai/)

## Original notes by slide

### Slide 1

00:00   /   14 sec     •     Open on the number. Go straight to the chart.  
  
Hi, I’m Justin Bowen. I’ve got a small Rails app with nineteen open issues and a chat box. I asked the chat to break those issues down by component. I’d like you to review the answer with me.

### Slide 2

00:00   /   14 sec     •     Open on the number. Go straight to the chart.  
  
Hi, I’m Justin Bowen. I’ve got a small Rails app with nineteen open issues and a chat box. I asked the chat to break those issues down by component. I’d like you to review the answer with me.

### Slide 3

Ask the room how they would know whether the assignment happened.  
  
The browser sidecar explored the seeded app. One of seven proposals asked for this change. The explorer marked it answerable because it could see the agent entry point. A separate replay with the same read-only tools showed the gap. The trace shows get_issue and three find_users calls. The agent missed Hana and had no update_issue tool. Issue #5 stayed unassigned at medium priority.  
  
Discovery   http://127.0.0.1:19457/activeagents/explorations/2  
Trace   http://127.0.0.1:19457/activeagents/traces?trace=21098a46-e0c4-4c56-bb80-02a18727aaf2  
Eval   http://127.0.0.1:19457/activeagents/evaluations/2/runs/1/results/2  
  
The three 10-second clips are in the Teasers folder. Transition to the chart by asking what can go wrong even when the agent only reads data.

### Slide 4

00:14   /   23 sec     •     Let someone suggest a check before counting the bars. The QR code opens the original Action Tracker demo repository. Leave the chart visible while people scan.  
  
If this chart came up in a pull request, what would you ask the author to test? Take a second with it. I’d start with the number at the top of the tracker. We’ve got nineteen open issues. Five for checkout, four for auth, and four more bars with two each. That’s seventeen. Where did the other two go?  
  
https://github.com/TonsOfFun/action_tracker

### Slide 5

00:14   /   23 sec     •     Let someone suggest a check before counting the bars. The QR code opens the original Action Tracker demo repository. Leave the chart visible while people scan.  
  
If this chart came up in a pull request, what would you ask the author to test? Take a second with it. I’d start with the number at the top of the tracker. We’ve got nineteen open issues. Five for checkout, four for auth, and four more bars with two each. That’s seventeen. Where did the other two go?  
  
https://github.com/TonsOfFun/action_tracker

### Slide 6

Follow the request through the app. Look for get_issue and three calls to find_users. The agent never calls update_issue. Next we trace the chart request in Rails.  
http://127.0.0.1:19457/activeagents/traces?trace=21098a46-e0c4-4c56-bb80-02a18727aaf2

### Slide 7

Play the 10-second Traces preview with sound.  
http://127.0.0.1:19457/activeagents/traces?trace=21098a46-e0c4-4c56-bb80-02a18727aaf2

### Slide 8

00:36   /   24 sec     •     This is the proposed RubyLLM port. The source app used a dashboard-built agent.  
  
Let’s take the bug from the original Action Tracker demo and rebuild that part with RubyLLM. Suppose your app already has this call. The controller has an authorized relation, the chat can call a counting tool, and a Rails view draws the result. If you already use RubyLLM, keep this code. The change I want to make first lives in an initializer.

### Slide 9

01:00   /   19 sec     •     Point at the required string. The scope is set by Rails, outside the model.  
  
This is the first version of the tool. It takes a component, runs a count, and returns an integer. Ask it about checkout and you get five. You can write a perfectly good unit test for that and still end up with a bad chart. Look at the input. Who decides which names to ask about?

### Slide 10

01:20   /   26 sec     •     If time is tight, show this one line, then jump to slide 10. That saves about 1 minute 42 seconds.  
  
Who’s already exporting traces from a Rails app? Once OpenTelemetry is configured, this line turns on RubyLLM’s instrumentation. Make one request and look for a chat span and a tool span with the same trace ID.  
  
https://github.com/crmne/ruby_llm/blob/v2.2.3/lib/ruby_llm/open_telemetry.rb

### Slide 11

01:46   /   22 sec     •     The SDK and HTTP exporter are application dependencies. Rails request instrumentation is a separate choice.  
  
For a fresh Rails app, these are the gems and the initializer. The SDK manages spans. The exporter speaks OTLP, the protocol for sending them. I’ll call the service tracker so we can find it later. That last line turns on RubyLLM’s built-in instrumentation. Now, where should the traces go?

### Slide 12

02:08   /   31 sec     •     Point to the host, then the path. The next slide shows the hosted configuration. Our replay uses a local receiver.  
  
The model still talks to the same provider. This setting tells OpenTelemetry where to send the trace. The hosted endpoint ends in /v1/traces. If you mount ActiveAgents in Rails, use the path under your mount. For today’s replay, both ends run on this Mac.  
  
https://api.activeagents.ai/v1/traces  
https://github.com/activeagents/activeagents-telemetry#opentelemetry  
https://github.com/open-telemetry/opentelemetry-ruby/tree/main/exporter/otlp

### Slide 13

02:40   /   28 sec     •     Never display a real key. The local receiver checks a dummy credential. Leave the hosted dashboard closed during this replay.  
  
For a hosted workspace, open Settings, then API Keys. Keep the key in the app’s secret store. The shell puts it into the authorization header, and the Ruby exporter decodes percent twenty into a space. These settings affect the whole process. Check any existing collector routes, then restart Rails and the workers that send traces.

### Slide 14

03:07   /   21 sec     •     The explicit parent is optional. This example shows the uninstrumented case.  
  
Here’s how I’ll check that the trace got there. A chat turn can make several model requests. In Rails I can use the current request span. This little script runs outside a request, so I’ll open a span around the question and print its trace ID. Now I have a value I can look for on the receiving end.

### Slide 15

03:28   /   28 sec     •     This is the actual loopback result of bundle exec ruby smoke.rb --baseline. No hosted traffic. For a missing trace, confirm the process restarted, check export errors and verify the workspace, full path and credentials.  
  
Here’s the output from the local demo. I used scripted model replies so we can repeat it. The Ruby exporter sent a request to the traces path. The receiver checked the header and the ActiveAgents decoder found eight spans with that same ID. On the hosted service, open Traces in the workspace, find the latest tracker run and compare that ID. That’s the check I’d do before debugging the model.

### Slide 16

03:56   /   24 sec     •     Point to the sample attributes. The local fixture requested six tools in a single round. A live model may take several rounds.  
  
Two model calls and six calls to the same tool. A span is one timed operation. In the tool span we can see its name and call ID. RubyLLM also reports token usage when the provider supplies it. Even with the text switched off, I can see the repeated counts. I still can’t tell which two tickets are missing.

### Slide 17

04:19   /   24 sec     •     These are alternative configurations. Never show a real token, customer prompt or credential.  
  
On the demo database, I can choose to include content. That lets me inspect the arguments. In a real app those same fields could include support tickets, private messages, or a tool result the user never sees. I’d keep the default and reproduce the problem on a small, scrubbed fixture. I’d also review what my other instrumentation records.

### Slide 18

04:44   /   21 sec     •     Use the named counts and the two seeded tickets. This is a reconstruction of the original failure.  
  
Here are the two rows we missed. Issue nineteen is a pricing page typo. Issue twenty one is a dark mode bug. Neither has a component. We made the model responsible for discovering every group by name, including a group with no name. That’s a lot to ask when the database already knows the answer.

### Slide 19

05:04   /   23 sec     •     Conceptual diff of the query strategy. The next slide shows the replacement tool.  
  
This is the change in responsibility. The old approach started with a list of names. Now we ask the database which groups exist. SQL gives us a group for null as well. We label that group for the view. In an app where people could create a component called No component, I’d keep the null key distinct and label it only at display time.

### Slide 20

05:28   /   23 sec     •     Pause on when plain Rails is enough. The two tools are alternatives for this exercise.  
  
I’ll register this tool in the same chat. There’s no argument for the model to fill in. Rails owns the scope. The database does the arithmetic. In the second local replay, the trace shows one tool call between the two model calls, and the answer has all nineteen issues. For a fixed report we can use that same query directly from Rails.

### Slide 21

This local replay required update_issue. The judge caught a missing tool. The next example shows how to test a query and a model response separately.  
http://127.0.0.1:19457/activeagents/evaluations/2/runs/1/results/2

### Slide 22

Play the 10-second Evals preview with sound.  
http://127.0.0.1:19457/activeagents/evaluations/2/runs/1/results/2

### Slide 23

05:51   /   22 sec     •     The fixture scope is supplied by the test. Also test that another user’s tickets stay out of scope.  
  
That’s the Rails test I’d want in the pull request. Give it four records. Three are open, one is closed. Two of the open ones have no component. The expected answer is a literal hash, which means I can tell whether the query is wrong without running another copy of the same query. We can run this on every commit without calling a model.

### Slide 24

06:13   /   26 sec     •     Read across the three examples. Ask the room why the middle one fails even though its total is correct.  
  
Now we replay the original question. The first example hides the unlabeled group. The total falls to seventeen. In the middle we restore it and move a single issue from auth to billing. The tool can still have run correctly. We still have nineteen. Look at the last column. Auth should be four and billing should be two. That’s why I want to inspect the data the user actually saw.

### Slide 25

06:39   /   30 sec     •     Pseudocode for the replay boundary. Use approved prompts or a rewritten fixture. Account for validation failures and missing charts.  
  
What do we save from the trace? The question is useful. The old sequence of tool calls is mostly useful for debugging. If I insist on those six calls, I’ll fail the new implementation for fixing the bug. Here I want the exact pairs that reached the view. I sort the rows so their order can change. A duplicate still fails. These two helper methods are app code. The tracing library doesn’t know what a correct chart means.

### Slide 26

07:09   /   26 sec     •     Keep results attributed to the earlier build. No latency or cost claim for the RubyLLM port.  
  
These numbers are from the earlier Action Tracker build. We ran the same question three times for each row. Sonnet went from seventeen to nineteen issues and from seven tool calls to two. Haiku went from drawing no chart to showing all nineteen in about three seconds. The original app counted rendering as a tool call. This Rails version can render directly. We’d need to measure it separately.

### Slide 27

07:35   /   30 sec     •     Earlier dashboard estimates. The failed answer cost $0.0533 within this bill. The 23.2K-token slow trace was a separate request.  
  
In a separate four-question evaluation, the estimated cost was about twenty three cents including the judge. One of those answers took roughly fifteen thousand input tokens and five hundred and sixty six output tokens. It was the failed chart. To evaluate the RubyLLM version I’d keep the inputs fixed, collect provider usage from each round, and compare costs only after checking results. Fewer calls alone won’t tell me what we saved.

### Slide 28

Where did the issue assignment test come from? The sidecar explored Action Tracker in five steps and proposed seven tests, including this one. Now consider what a user might try after seeing the chart.  
http://127.0.0.1:19457/activeagents/explorations/2

### Slide 29

Play the 10-second AI Feature Explorer preview with sound.  
http://127.0.0.1:19457/activeagents/explorations/2

### Slide 30

08:05   /   21 sec     •     Pause for an answer. If you’re showing the replay, switch to the chart now. Select Show open checkout issues. Open the run 8 trace and choose Conversation. Return to slide 22.  
  
Where would you click first? Checkout has five issues. Here’s the saved Action Tracker run. The button opens all five, and ActiveAgents shows the grouped result alongside the chart. Now look at the two issues with no component. What if that bar opened a list too?  
  
Chart  
http://127.0.0.1:19456/dashboard  
  
Checkout list  
http://127.0.0.1:19456/dashboard?checkout=1  
  
Chart trace  
http://127.0.0.1:19456/activeagents/traces?trace=ab31de6d-542f-4a91-b3af-599d4186b7be  
  
Checkout trace  
http://127.0.0.1:19456/activeagents/traces?trace=cb769bd4-f3ce-4101-bee4-73ece4869fa4  
  
Audience QR  
https://github.com/TonsOfFun/action_tracker

### Slide 31

08:26   /   25 sec     •     The recorded checkout button works. The No component link is a proposal.  
  
I’d like the same shortcut for the two issues without a component. We can reuse the existing issue list and filter for a blank component. Keep the original question in the agent evaluation. In a Rails system test, click the bar and check that we get exactly issues nineteen and twenty-one.

### Slide 32

08:51   /   16 sec     •     Pause so people can read the names.  
  
Before we wrap up, I want to thank the people who’ve contributed to Active Agent over the years. Alex, Andy, and J, you contributed 41 commits in the last 30 days alone. Thank you for all the work you put in.  
  
Source: https://github.com/activeagents/activeagent/commits/79206119c00c4f601f1bca5702bb34785af0de64  
Non-merge commits on main, excluding the presenter and bots. Seven all-time leaders, including the four-way tie for fourth. The three recent contributors made 22, 18 and 1 commits respectively. The 30-day window ends December 15, 2026 at 10:44 a.m. Pacific.

### Slide 33

09:07   /   18 sec     •     Acknowledge both teams.  
  
A special thanks to our enterprise partners. The teams at Combinaut.com and Sparkle, and at ScaleLabs.Dev and OpenRangeDevs. Thanks for sharing the problems you’re solving in your Rails apps and helping us decide what to build next.

### Slide 34

09:25   /   29 sec     •     Pause after the opening question. Give people time to read the prompt and scan ActiveAgents.ai. Leave this slide up for questions.  
  
What’s the last answer in your app that you had to double-check? That’s the one I’d start with. Give your coding agent this prompt. Ask it to use ActiveAgents evals to replay that question on test data and show you the two answers side by side. In our chart, I’d want to see every bar, including those two issues with no component. What would you look for in yours?  
  
Prompt  
Ask me for one question our app got wrong and what the user should have seen. Use ActiveAgents evals to replay it on test data. Show the expected and actual answers side by side.  
  
https://activeagents.ai/  
https://github.com/activeagents/activeagent/blob/main/docs/framework/evaluations.md#rubyllm-hosts
