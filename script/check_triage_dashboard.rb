# Run with bin/rails runner script/check_triage_dashboard.rb CHART_RUN_ID [FOLLOW_UP_RUN_ID]
# Check against the same backlog snapshot the agent was asked about.
run = ActionAgent::AgentRun.find(ARGV.fetch(0))
abort "The run failed." unless run.complete?

expected = Issue.where(status: "open").group(:component).count.transform_keys { |key| key || "none" }
blocks = Assistant.ui_blocks(run)
chart = blocks.find { |block| block["type"] == "chart" }
abort "Missing grouped counting tool." unless Assistant.tools_called(run).include?("count_issues_by")
abort "Missing bar chart." unless chart && chart.fetch("chart", "bar") == "bar"

rows = Array(chart["data"])
series = Array(chart["series"]).first
counts = rows.to_h do |row|
  abort "A chart row is missing its label or count: #{row.inspect}" unless row.is_a?(Hash) && row.key?(chart["x"]) && row.key?(series)
  label = row.fetch(chart.fetch("x")).to_s.strip.downcase
  label = "none" if ["", "unassigned", "uncategorized", "no component", "(none)"].include?(label)
  count = Integer(row.fetch(series).to_s, 10, exception: false)
  abort "Invalid group count in #{row.inspect}" unless count
  [ label, count ]
end
abort "Expected #{expected.inspect}, received #{rows.inspect}" unless counts == expected && rows.size == expected.size

choice = blocks.any? do |block|
  block["type"] == "choices" && Array(block["options"]).include?("Show open checkout issues")
end
abort "Missing checkout drill-down button." unless choice
puts "Run ##{run.id} passed. All #{counts.size} component counts match #{counts.values.sum} open issues, with the checkout drill-down."

if ARGV[1]
  followup = run.agent.agent_runs.find(ARGV[1])
  context = run.input_params["context_id"]
  abort "Expected the checkout choice in the same chat." unless context.present? &&
    followup.input_params["context_id"] == context && followup.input_prompt == "Show open checkout issues"
  abort "The checkout turn failed." unless followup.complete?
  table = Assistant.ui_blocks(followup).find { |block| block["type"] == "table" }
  abort "Missing checkout table." unless table
  issue_column = Array(table["columns"]).index { |name| name.to_s.casecmp?("Issue") }
  abort "Missing Issue column." unless issue_column
  ids = Array(table["rows"]).map do |row|
    match = /#(\d+)\b/.match(Array(row)[issue_column].to_s)
    abort "Missing issue number in #{row.inspect}" unless match
    match[1].to_i
  end
  expected_ids = Issue.where(status: "open", component: "checkout").order(:id).ids
  abort "Expected checkout issues #{expected_ids}, received #{ids}." unless ids.sort == expected_ids
  puts "Run ##{followup.id} passed. The generated table matches checkout issues #{ids.sort.join(', ')}."
end
