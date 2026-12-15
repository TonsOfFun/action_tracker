# script/issue_breakdown.rb
# Run in a throwaway Rails app. Uses a separate in-memory SQLite connection.
require "json"
require "active_record"
require "ruby_llm"

class DemoRecord < ActiveRecord::Base
  self.abstract_class = true
  establish_connection(adapter: "sqlite3", database: ":memory:")
end

class DemoIssue < DemoRecord
  self.table_name = "demo_issues"
end

DemoRecord.connection.create_table(:demo_issues) do |t|
  t.string :status
  t.string :component
  t.integer :project_id
end

# The 19 open issues in the original Action Tracker seed.
fixture = JSON.parse(File.read(File.join(__dir__, "issues.json")))
fixture.each do |row|
  DemoIssue.create!(id: row.fetch("id"), project_id: 1, status: row.fetch("status"), component: row["component"])
end
DemoIssue.create!(project_id: 2, status: "open", component: "auth")

# This is a fixed demo scope. In an app, derive it from the signed-in user.
scope = DemoIssue.where(project_id: 1)
names = %w[checkout auth billing search notifications api]
expected = { "checkout" => 5, "auth" => 4, "billing" => 2, "search" => 2,
             "notifications" => 2, "api" => 2, "No component" => 2 }

class CountIssues < RubyLLM::Tool
  description "Count open issues in one component"
  parameter :component, type: :string

  def initialize(scope) = @scope = scope

  def execute(component:)
    @scope.where(status: "open", component:).count
  end
end

class OpenIssuesByComponent < RubyLLM::Tool
  description "Count every open issue by component"

  def initialize(scope) = @scope = scope

  def execute
    @scope.where(status: "open")
          .group(:component).count
          .transform_keys { |key| key || "No component" }
  end
end

# Compare each rendered pair, including duplicates. Reject malformed output.
def matches?(bars, expected)
  return false unless bars.is_a?(Array) && bars.all? { |r|
    r.is_a?(Array) && r.size == 2 && r[0].is_a?(String) && r[1].is_a?(Integer)
  }
  bars.sort == expected.to_a.sort
end

counter = CountIssues.new(scope)
grouped = OpenIssuesByComponent.new(scope)
before = names.map { |name| [name, counter.execute(component: name)] }
after = grouped.execute.to_a
wrong = expected.merge("auth" => 3, "billing" => 3).to_a

raise "Fixture changed" unless scope.where(status: "open").count == 19
raise "Unexpected baseline" unless before.sum(&:last) == 17 && !matches?(before, expected)
raise "Grouped query failed" unless matches?(after, expected)
raise "False pass" unless wrong.sum(&:last) == 19 && !matches?(wrong, expected)
raise "Duplicate bar accepted" if matches?(after + [["auth", 4]], expected)

puts "Named counts     17 of 19   FAIL as expected"
puts "Grouped count    19 of 19   PASS"
puts "Wrong split      19 of 19   FAIL as expected"

# Everything above is deterministic and calls the two tools directly.
mode = ENV.fetch("REPLAY", "off")
exit if mode == "off"
abort "Choose REPLAY=baseline or REPLAY=grouped" unless %w[baseline grouped].include?(mode)
tool = mode == "baseline" ? counter : grouped
question = "Break down open issues by component"
format_rule = <<~PROMPT
  Use the available tool for counts. Return only a JSON array of pairs.
  Each pair contains a component label and an integer count.
  Preserve the labels exactly. Include all groups with a positive count.
  The named components are #{names.join(", ")}.
PROMPT

# The SDK and RubyLLM instrumentation are enabled by the telemetry initializer.
tracer = OpenTelemetry.tracer_provider.tracer("action_tracker")
begin
  response = tracer.in_span("issues.breakdown") do |span|
    span.set_attribute("demo.variant", mode)
    DEMO_TRACE_ID = span.context.hex_trace_id
    puts "Trace ID  #{DEMO_TRACE_ID}"
    RubyLLM.chat(model: ENV.fetch("DEMO_MODEL"), protocol: ENV["DEMO_PROTOCOL"]&.to_sym)
           .with_instructions(format_rule)
           .with_tools(tool)
           .ask(question)
  end
  bars = JSON.parse(response.content.to_s)
  if defined?(SCRIPTED_BASELINE) && SCRIPTED_BASELINE
    raise "Expected the six named components" unless bars.sort == before.sort && !matches?(bars, expected)
    puts "Replay caught the missing group (17 of 19)"
  else
    abort "FAIL — missing, extra or incorrect bars" unless matches?(bars, expected)
    puts "PASS — all chart values match"
  end
rescue JSON::ParserError
  abort "FAIL — expected JSON chart data"
ensure
  OpenTelemetry.tracer_provider.force_flush
end
