# Run with bin/rails runner spikes/laravel-rust/check.rb TRACE_ID
trace_id = ARGV.fetch(0)
trace = ActionAgent.trace_model.find_by!(service_name: "laravel-issue-triage", trace_id: trace_id)
messages = ActionAgent::TraceInteractionSerializer.new(trace).detail.fetch(:messages)
title = messages.find { |message| message[:role] == "user" }&.fetch(:content)
answer = messages.reverse_each.find { |message| message[:role] == "assistant" }&.fetch(:content)
issue = Issue.find_by!(title: title)
abort "Missing component on issue ##{issue.id}" if issue.component.blank?

passed = answer.to_s.strip == issue.component
puts "#{passed ? 'PASS' : 'FAIL'} issue ##{issue.id} expected=#{issue.component.inspect} actual=#{answer.inspect}"
puts "trace=#{trace_id} spans=#{trace.spans.pluck('type').join(',')} tokens=#{trace.total_input_tokens}/#{trace.total_output_tokens}"
puts "Open /activeagents/console/traces/#{trace.id}"
exit 1 unless passed
