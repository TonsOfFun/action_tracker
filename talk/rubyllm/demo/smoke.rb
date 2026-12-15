# Loopback only. Scripted model responses, real RubyLLM, SQL, OTLP & decoder.
require "webrick"
require "json"
require "activeagents/telemetry"
ENV.delete_if { |key, _| key.start_with?("OTEL_", "OPENAI_") || key.downcase.end_with?("_proxy") }
path = ARGV.include?("--mounted") ? "/activeagents/api/traces" : "/v1/traces"
server = WEBrick::HTTPServer.new(BindAddress: "127.0.0.1", Port: 0, AccessLog: [],
  Logger: WEBrick::Log.new($stderr, WEBrick::Log::ERROR))
base = "http://127.0.0.1:#{server.config[:Port]}"
ENV["OTEL_TRACES_EXPORTER"] = "otlp"
ENV["OTEL_EXPORTER_OTLP_TRACES_ENDPOINT"] = base + path
ENV["OTEL_EXPORTER_OTLP_TRACES_HEADERS"] = "Authorization=Bearer%20fixture-only"
ENV["DEMO_MODEL"] = "gpt-4o-mini"
SCRIPTED_BASELINE = ARGV.include?("--baseline")
ENV["REPLAY"] = SCRIPTED_BASELINE ? "baseline" : "grouped"
ENV["DEMO_PROTOCOL"] = "chat_completions"
require_relative "telemetry"
RubyLLM.configure do |config|
  config.openai_api_key = "fixture-only"
  config.openai_api_base = base + "/v1"
end

batches = Queue.new
server.mount_proc(path) do |req, res|
  raise "Bad request" unless req.request_method == "POST" && req.path == path
  raise "Bad header" unless req["authorization"] == "Bearer fixture-only"
  batches << ActiveAgents::Telemetry::OTLP.decode(req.body, content_type: req["content-type"],
    content_encoding: req["content-encoding"])
  res["Content-Type"] = "application/x-protobuf"
  res.body = ""
end
server.mount_proc("/v1/chat/completions") do |req, res|
  payload = JSON.parse(req.body)
  last = payload.fetch("messages").last
  answered = last["role"] == "tool"
  if answered
    rows = if SCRIPTED_BASELINE
      counts = payload["messages"].select { |m| m["role"] == "tool" }.map { |m| Integer(m.fetch("content")) }
      %w[checkout auth billing search notifications api].zip(counts)
    else
      JSON.parse(last.fetch("content")).to_a
    end
    message = {role: "assistant", content: rows.to_json}
  else
    name = payload.fetch("tools").first.fetch("function").fetch("name")
    args = SCRIPTED_BASELINE ? %w[checkout auth billing search notifications api].map { |c| {component: c} } : [{}]
    calls = args.each_with_index.map do |arg, i|
      {type: "function", id: "call_#{i}", function: {name: name, arguments: arg.to_json}}
    end
    message = {role: "assistant", content: nil, tool_calls: calls}
  end
  res["Content-Type"] = "application/json"
  res.body = {id: "chatcmpl-fixture", object: "chat.completion", created: Time.now.to_i,
    model: ENV["DEMO_MODEL"], choices: [{index: 0, message: message, finish_reason: answered ? "stop" : "tool_calls"}],
    usage: {prompt_tokens: 12, completion_tokens: 8, total_tokens: 20}}.to_json
end

thread = Thread.new { server.start }
begin
  require_relative "issue_breakdown"
  traces = []
  traces.concat(batches.pop.traces) until batches.empty?
  raise "No trace received" if traces.empty?
  raise "Unexpected trace" unless traces.all? { |t| t["trace_id"] == DEMO_TRACE_ID && t["service_name"] == "tracker" }
  spans = traces.flat_map { |t| t.fetch("spans") }.reject { |s| s["type"] == "root" }
  operations = spans.map { |s| s.fetch("attributes").fetch("gen_ai.operation.name") }
  tool_count = SCRIPTED_BASELINE ? 6 : 1
  raise "Unexpected spans" unless operations.tally == {"chat" => 2, "execute_tool" => tool_count}
  raise "Prompt captured" if traces.to_json.include?("Break down open issues")
  puts "POST #{path}   Bearer header verified"
  puts "tracker   #{traces.first['trace_id']}"
  puts spans.map { |s| s.fetch("name") }
  puts "PASS — #{spans.size} GenAI spans matched"
ensure
  server.shutdown
  thread.join
end
