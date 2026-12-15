# Action Tracker · Rails, RubyLLM and ActiveAgents

This demo reproduces one question from [Action Tracker](https://github.com/TonsOfFun/action_tracker) with an in-memory SQLite database. The app uses Active Record and RubyLLM. ActiveAgents receives telemetry. The receiver gem is here for a local check of the OTLP payload.

## Reproduce the talk offline

Use Ruby 3.4 and Bundler. Run these commands from this directory. Installing gems requires network access. The replays run on loopback without credentials.

```sh
bundle install
bundle exec ruby issue_breakdown.rb
bundle exec ruby rails_smoke.rb --baseline
bundle exec ruby rails_smoke.rb
bundle exec ruby rails_smoke.rb --mounted
```

The first command after installation checks the counts without calling a model. The next three boot a minimal Rails app. For the same checks without Rails boot, substitute `smoke.rb`. Every replay uses scripted model replies, real RubyLLM tool execution and a local HTTP receiver that checks a dummy bearer token and decodes the actual OTLP export with ActiveAgents. The mounted option tests the alternate path on loopback.

- The named replay returns 17 issues. The missing group is an expected failure. Two chat spans and six tool spans share one ID.
- The grouped replay returns all 19. Two chat spans and one tool span share one ID.
- The wrong split fixture moves one count from auth to billing. Its total still passes, so the demo checks each label and count. It also checks for duplicate rows.
- The screenshots use the IDs in captures/base.log and captures/grouped.log. Every new run generates a new ID. The provider fixture’s model label and token usage are fictional. No usage was billed.
- The HTML deck uses independent local data for the chart interactions. This is a focused reconstruction of the counting feature. The proposed browser explorer and filtered view are prototypes.

## Send traces from a separate demo Rails process

This section is optional. A live replay sends data to your model provider and telemetry destination and can incur charges. Keep credentials out of demos and source control.

1. Use a throwaway Rails app with SQLite and a configured RubyLLM model provider. Add ruby_llm 2.2.3, opentelemetry-sdk and opentelemetry-exporter-otlp. The receiver gem and WEBrick are only for the local checks. If Rails already exports spans, reuse the SDK configuration and add `RubyLLM::OpenTelemetry.enable` after it. Otherwise copy telemetry.rb into config/initializers. This demo uses metadata only. Review other instrumentation before exporting.
2. Place issue_breakdown.rb and issues.json together under script/. The sample deliberately uses an isolated in-memory connection. The fixture includes a second project as a scope check. In your app, derive the relation from the signed-in user.
3. In the target ActiveAgents workspace open Settings → API Keys. Inject ACTIVEAGENTS_API_KEY from your secret store. The key is separate from the model provider credential. Source endpoint.sh in the shell that launches Rails. Keep shell tracing off.
4. The file sets the following variables for direct export over HTTP with protobuf.

```sh
export OTEL_TRACES_EXPORTER=otlp
export OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=\
"https://api.activeagents.ai/v1/traces"
export OTEL_EXPORTER_OTLP_TRACES_HEADERS=\
"Authorization=Bearer%20${ACTIVEAGENTS_API_KEY}"
```

The shell expands the key variable. The Ruby exporter decodes %20 to a space. A deployment system that takes literal values must construct the header from the secret itself. The traces-specific endpoint takes the full URL. The general OTEL_EXPORTER_OTLP_ENDPOINT takes a base URL and appends /v1/traces for traces. Avoid appending the path twice.

For self-hosting, replace the endpoint in your copy of endpoint.sh with `https://your-app.example.com/activeagents/api/traces`. Substitute the real host and engine mount. Use a matching API key. If the app already exports through a collector, route the desired spans there. Changing the application exporter can redirect every trace it sends.

5. Restart any persistent app or worker processes with the new settings. For a one-off check with your configured provider, set DEMO_MODEL to an available tool-capable model, then run from the app root with the path to endpoint.sh adjusted.

```sh
. ./endpoint.sh
REPLAY=grouped bin/rails runner script/issue_breakdown.rb
```

Open Traces in the same workspace. Look for service tracker at the time of the request. Compare the printed trace ID and inspect the model and tool spans. A short-lived runner calls force_flush before exit. A chart pass only confirms the answer. Check delivery separately. Live models may choose different tool sequences. The local scripts deliberately override destination and credentials and cannot serve as a hosted check.

If a trace is missing, verify the effective URL without logging headers. Check the exporter logs, workspace, authorization, mount, sampling and collector routing. Inspect a 401 or 403 for a key or workspace mismatch and a 404 for a path mismatch.

## For teams using the ActiveAgents RubyLLM adapter

The presentation uses RubyLLM’s native OpenTelemetry instrumentation. The separate activeagents-telemetry-ruby_llm adapter can configure the destination directly. Use one integration to avoid duplicate reports. This alternative is provided for reference and is outside the smoke test.

```ruby
# With activeagents-telemetry-ruby_llm in the Rails Gemfile
ActiveAgents::Telemetry.configure do |config|
  config.endpoint = ENV.fetch("ACTIVEAGENTS_ENDPOINT", "https://api.activeagents.ai/v1/traces")
  config.api_key = ENV.fetch("ACTIVEAGENTS_API_KEY")
  config.service_name = "tracker"
end
ActiveAgents::Telemetry::RubyLLM.subscribe!
```

ACTIVEAGENTS_ENDPOINT here is an application-defined variable read explicitly by the initializer. The adapter aggregates spans differently.

[ActiveAgents OTLP guide](https://github.com/activeagents/activeagents-telemetry#opentelemetry) · [RubyLLM instrumentation](https://github.com/crmne/ruby_llm/blob/v2.2.3/lib/ruby_llm/open_telemetry.rb) · [Ruby HTTP exporter](https://github.com/open-telemetry/opentelemetry-ruby/tree/main/exporter/otlp)
