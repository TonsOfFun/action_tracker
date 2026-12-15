# From RubyLLM traces to Rails tests

Justin Bowen · SF Ruby · Rehearsal 7 · 9m 20.6s

## Before presenting

Use the arrow keys to advance and N for notes. The HTML deck works offline. The recorded setup runs from 02:08.8 to 03:56.1. The endpoint walkthrough starts at slide 7.

- At 00:14, ask the audience what they would test. Give them time to add up the six bars.
- At 01:20, ask who already has OpenTelemetry. Show the RubyLLM line first. Skip the fresh SDK install if the room knows it.
- At 02:08, split the endpoint into its host and path, then show how the shell supplies a workspace key. Switch back to hosted before advancing.
- At 03:28, match the trace ID from the app to the one the local receiver decoded. The scripted replies make the missing group reproducible. No credentials appear in the slides.
- At 06:13, switch from Missing group to Correct, then Wrong split. Let someone point out why 19 can still fail. Restore Correct.
- At 08:05, ask which bar they’d open. Click No component, then Review the filter. The explorer and the feature are a proposal.
- At 08:51, ask which answer people last double-checked. Pause. Let them read the prompt. Leave the [ActiveAgents.ai](https://activeagents.ai/) code visible during questions.

## Closing prompt

> Ask me for one question our app got wrong and what the user should have seen. Use ActiveAgents evals to replay it on test data. Show the expected and actual answers side by side.

The deck’s **Copy prompt** button copies those three sentences. The audience can paste them into a coding agent with their own repository open. The QR opens the ActiveAgents homepage.

If someone asks how to answer the coding agent, use the demo question, “Break down the open issues by component.” Tell it to compare each label and count with the seeded backlog. Expect seven bars covering 19 open issues, including two without a component. The first attempt showed six bars covering 17. A total of 19 can still hide the wrong split.

For a RubyLLM app, the [ActiveAgents evals guide](https://github.com/activeagents/activeagent/blob/main/docs/framework/evaluations.md#rubyllm-hosts) describes the replay integration. The app supplies the callable that runs a question. A trace gives context, and the developer supplies the expected result. Use a test database and stub side effects. A replay with a real model can incur charges.

## Audience links

Slides 2 and 21 link to the [original Action Tracker demo source and runbook](https://github.com/TonsOfFun/action_tracker). The original app uses a dashboard-built agent. The RubyLLM reconstruction shown in this talk is packaged separately. The QR on slide 23 opens [ActiveAgents.ai](https://activeagents.ai/). Each code also works as a clickable link in the deck.

## Setup reference

The model provider and the telemetry host have separate settings. RubyLLM 2.2.3 ships OpenTelemetry support. The SDK, exporter and call to enable instrumentation are explicit. Configure the provider once and leave content capture disabled.

```ruby
# Gemfile
gem "ruby_llm", "2.2.3"
gem "opentelemetry-sdk"
gem "opentelemetry-exporter-otlp"
# config/initializers/telemetry.rb
require "opentelemetry/sdk"
require "opentelemetry/exporter/otlp"
OpenTelemetry::SDK.configure { |c| c.service_name = "tracker" }
RubyLLM::OpenTelemetry.enable
```

In ActiveAgents, open Settings → API Keys for the target workspace. Inject ACTIVEAGENTS_API_KEY from the secret store before running this snippet in the shell that starts the demo. Keep shell tracing off.

```sh
export OTEL_TRACES_EXPORTER=otlp
export OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=\
"https://api.activeagents.ai/v1/traces"
export OTEL_EXPORTER_OTLP_TRACES_HEADERS=\
"Authorization=Bearer%20${ACTIVEAGENTS_API_KEY}"
```

**Hosted** · Use the whole URL `https://api.activeagents.ai/v1/traces`. The traces-specific variable takes the final URL. The generic `OTEL_EXPORTER_OTLP_ENDPOINT` takes a base URL and the Ruby exporter appends the signal path. The Ruby HTTP exporter decodes %20 into a space. In a deployment system without shell interpolation, build the header in the secret configuration.

**Self-hosted** · Use `https://your-app.example.com/activeagents/api/traces` with the actual host, engine mount and matching key. Restart Rails and the relevant workers. Existing collectors can fan out to additional destinations.

**Verification** · Trigger one turn, flush short-lived scripts, and compare the trace ID in the app with the newest matching run under Traces. Check the service name, timestamps and tool names. The recorded experiment uses a local HTTP receiver, the ActiveAgents decoder and a scripted model. No hosted request was made.

## Numbers behind the talk

| Source | Result | What it measures |
|---|---|---|
| Local named replay | 17 of 19 · 2 chat + 6 tool spans | Six named groups omit issues #19 and #21 |
| Local grouped replay | 19 of 19 · 2 chat + 1 tool span | One grouped query includes uncategorized issues |
| Original Action Tracker | Sonnet 7 → 2 calls · Haiku 25–33 → 3 | Three attempts per model and query strategy, including the rendering tool |
| Earlier four-question evaluation | $0.2273 estimated | 4 × $0.0539 average answer cost + $0.0117 for judging |
| Failed chart in that evaluation | 14.9K input + 566 output · $0.0533 | Included in the suite total |

No full-suite token total was available. The earlier 23.2K-token trace was a separate request. The original runs do not establish a dollar saving for the RubyLLM implementation. The scripted provider supplies dummy usage and should never be used for cost estimates.

## Timed narration

### 00:00 · 01 · From RubyLLM traces to Rails tests

*Open on the number. Go straight to the chart.*

Hi, I’m Justin Bowen. I’ve got a small Rails app with nineteen open issues and a chat box. I asked the chat to break those issues down by component. I’d like you to review the answer with me.

### 00:14 · 02 · What would you test?

*Let someone suggest a check before counting the bars. The QR code opens the original Action Tracker demo repository. Leave the chart visible while people scan.*

If this chart came up in a pull request, what would you ask the author to test? Take a second with it. I’d start with the number at the top of the tracker. We’ve got nineteen open issues. Five for checkout, four for auth, and four more bars with two each. That’s seventeen. Where did the other two go?

### 00:36 · 03 · Follow one question through the app

*This is the proposed RubyLLM port. The source app used a dashboard-built agent.*

Let’s take the bug from the original Action Tracker demo and rebuild that part with RubyLLM. Suppose your app already has this call. The controller has an authorized relation, the chat can call a counting tool, and a Rails view draws the result. If you already use RubyLLM, keep this code. The change I want to make first lives in an initializer.

### 01:00 · 04 · One component per call

*Point at the required string. The scope is set by Rails, outside the model.*

This is the first version of the tool. It takes a component, runs a count, and returns an integer. Ask it about checkout and you get five. You can write a perfectly good unit test for that and still end up with a bad chart. Look at the input. Who decides which names to ask about?

### 01:20 · 05 · If Rails already exports traces

*Distinguish the model provider from the tracer provider. An exporter still needs to be configured.*

Quick show of hands. Who’s already sending traces out of a Rails app? If that’s you, this is the line I’d start with. RubyLLM ships the instrumentation. It uses your existing tracer provider. Leave the provider, the prompts and the tool definitions alone. Make one request, then look for a chat span and a tool span under the request’s trace ID.

### 01:46 · 06 · Starting with a plain Rails app

*The SDK and HTTP exporter are application dependencies. Rails request instrumentation is a separate choice.*

For a fresh Rails app, these are the gems and the initializer. The SDK manages spans. The exporter speaks OTLP, the protocol for sending them. I’ll call the service tracker so we can find it later. That last line turns on RubyLLM’s built-in instrumentation. Now, where should the traces go?

### 02:08 · 07 · Set the ActiveAgents telemetry host

*Toggle Self-hosted and back. The engine example assumes the default mount. OTEL_EXPORTER_OTLP_ENDPOINT is a separate base URL setting that appends /v1/traces. Keep an existing collector if it already routes your traffic.*

The model still goes to the same provider. We’re choosing where OpenTelemetry sends traces. I’ll use the hosted ActiveAgents service. The host is api dot active agents dot A I. The path is slash V one slash traces. The traces endpoint setting takes that entire URL. If you host the dashboard in Rails, the path follows the engine mount. You can see how the URL changes here. Let’s switch back to hosted.

### 02:40 · 08 · Connect the exporter before Rails boots

*The shell expands ACTIVEAGENTS_API_KEY. Set it securely first and keep shell tracing off. Use credentials for the selected destination. Never show the key. If you already have an exporter, review its routing before changing process-wide settings.*

In the ActiveAgents workspace, open Settings, then API Keys. I keep that key in the app’s secret store. Here the shell puts it into the authorization header. The Ruby exporter decodes percent twenty into the space after Bearer. These settings apply to the whole process. If you already have a collector, you can route traces from there instead. I’ll restart the demo app with these settings.

### 03:07 · 09 · Keep the tool calls together

*The explicit parent is optional. This example shows the uninstrumented case.*

Here’s how I’ll check that the trace got there. A chat turn can make several model requests. In Rails I can use the current request span. This little script runs outside a request, so I’ll open a span around the question and print its trace ID. Now I have a value I can look for on the receiving end.

### 03:28 · 10 · Match the trace ID at both ends

*This is the actual loopback result of bundle exec ruby smoke.rb --baseline. No hosted traffic. For a missing trace, confirm the process restarted, check export errors and verify the workspace, full path and credentials.*

Here’s the output from the local demo. I used scripted model replies so we can repeat it. The Ruby exporter sent a request to the traces path. The receiver checked the header and the ActiveAgents decoder found eight spans with that same ID. On the hosted service, open Traces in the workspace, find the latest tracker run and compare that ID. That’s the check I’d do before debugging the model.

### 03:56 · 11 · What RubyLLM sends

*Expand the sample fields. All six calls were requested together in this scripted replay. A real model can take several rounds.*

Two model calls and six calls to the same tool. A span is one timed operation. Open one of the tool spans and we can see its name and call ID. RubyLLM also reports token usage when the provider supplies it. Even with the text switched off, I can see the repeated counts. I still can’t tell which two tickets are missing.

### 04:19 · 12 · What did we actually ask the tool?

*These are alternative configurations. Never show a real token, customer prompt or credential.*

On the demo database, I can choose to include content. That lets me inspect the arguments. In a real app those same fields could include support tickets, private messages, or a tool result the user never sees. I’d keep the default and reproduce the problem on a small, scrubbed fixture. I’d also review what my other instrumentation records.

### 04:44 · 13 · Six correct counts missed two issues

*Use the named counts and the two seeded tickets. This is a reconstruction of the original failure.*

Here are the two rows we missed. Issue nineteen is a pricing page typo. Issue twenty one is a dark mode bug. Neither has a component. We made the model responsible for discovering every group by name, including a group with no name. That’s a lot to ask when the database already knows the answer.

### 05:04 · 14 · Let the database find the groups

*Conceptual diff of the query strategy. The next slide shows the replacement tool.*

This is the change in responsibility. The old approach started with a list of names. Now we ask the database which groups exist. SQL gives us a group for null as well. We label that group for the view. In an app where people could create a component called No component, I’d keep the null key distinct and label it only at display time.

### 05:28 · 15 · One tool returns the complete breakdown

*Pause on when plain Rails is enough. The two tools are alternatives for this exercise.*

I’ll register this tool in the same chat. There’s no argument for the model to fill in. Rails owns the scope. The database does the arithmetic. In the second local replay, the trace shows one tool call between the two model calls, and the answer has all nineteen issues. For a fixed report we can use that same query directly from Rails.

### 05:51 · 16 · Test the query without a model

*The fixture scope is supplied by the test. Also test that another user’s tickets stay out of scope.*

That’s the Rails test I’d want in the pull request. Give it four records. Three are open, one is closed. Two of the open ones have no component. The expected answer is a literal hash, which means I can tell whether the query is wrong without running another copy of the same query. We can run this on every commit without calling a model.

### 06:13 · 17 · Can a correct tool produce a wrong chart?

*Try Missing group, then Wrong split, then Correct. The controls simulate changes after the tool call.*

Now we replay the original question. In the first example I hide the unlabeled group. The total falls to seventeen. Let’s restore it. This time I’ll move a single issue from auth to billing. The tool can still have run correctly. We still have nineteen. But auth should be four and billing should be two. That’s why I want to inspect the data the user actually saw.

### 06:39 · 18 · Keep one check at each boundary

*Pseudocode for the replay boundary. Use approved prompts or a rewritten fixture. Account for validation failures and missing charts.*

What do we save from the trace? The question is useful. The old sequence of tool calls is mostly useful for debugging. If I insist on those six calls, I’ll fail the new implementation for fixing the bug. Here I want the exact pairs that reached the view. I sort the rows so their order can change. A duplicate still fails. These two helper methods are app code. The tracing library doesn’t know what a correct chart means.

### 07:09 · 19 · What changed in the earlier demo?

*Keep results attributed to the earlier build. No latency or cost claim for the RubyLLM port.*

These numbers are from the earlier Action Tracker build. We ran the same question three times for each row. Sonnet went from seventeen to nineteen issues and from seven tool calls to two. Haiku went from drawing no chart to showing all nineteen in about three seconds. The original app counted rendering as a tool call. This Rails version can render directly. We’d need to measure it separately.

### 07:35 · 20 · What did we pay to learn that?

*Earlier dashboard estimates. The failed answer cost $0.0533 within this bill. The 23.2K-token slow trace was a separate request.*

In a separate four-question evaluation, the estimated cost was about twenty three cents including the judge. One of those answers took roughly fifteen thousand input tokens and five hundred and sixty six output tokens. It was the failed chart. To evaluate the RubyLLM version I’d keep the inputs fixed, collect provider usage from each round, and compare costs only after checking results. Fewer calls alone won’t tell me what we saved.

### 08:05 · 21 · Where would you click next?

*Pause for the room. Point to the demo source QR code before selecting No component. The repository has the original app and setup instructions.*

If you were running triage, where would you click next? I’d click the two with no component. We want to know who should pick them up. The chart started as an answer in chat. Now we have a specific interaction to try with the team. The code on the right takes you to the original Action Tracker demo on GitHub.

### 08:26 · 22 · Open the two issues behind that bar

*The discovery and filtered-list steps are a proposed interaction. The earlier prototype simulated the explorer and coding agent.*

Here’s an idea for the browser explorer. It sees the existing issue filters and proposes a question a teammate might ask. A reviewer tries the generated chart and asks for this link. The implementation can reuse the existing issue list with a filter for an empty component. I’d keep the question in the agent evaluation, and cover the click with a regular Rails system test.

*Select Review the filter to show the proposed acceptance check.*

### 08:51 · 23 · Ask your coding agent

*Give the room a moment to think of an example. Point to the prompt, then pause for questions. The QR code opens ActiveAgents.ai. Copy prompt is available in the deck.*

What’s the last answer in your app that you had to double-check? That’s the one I’d start with. Give your coding agent this prompt. Ask it to use ActiveAgents evals to replay that question on test data and show you the two answers side by side. In our chart, I’d want to see every bar, including those two issues with no component. What would you look for in yours?

## Source links

- [Original Action Tracker and seed data](https://github.com/TonsOfFun/action_tracker/blob/main/db/seeds.rb)
- [RubyLLM 2.2.3 instrumentation](https://github.com/crmne/ruby_llm/blob/v2.2.3/lib/ruby_llm/open_telemetry.rb)
- [ActiveAgents endpoint and OTLP decoder](https://github.com/activeagents/activeagents-telemetry#opentelemetry)
- [Ruby OpenTelemetry HTTP exporter](https://github.com/open-telemetry/opentelemetry-ruby/tree/main/exporter/otlp)
