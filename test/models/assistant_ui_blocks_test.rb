require "test_helper"

class AssistantUiBlocksTest < ActionView::TestCase
  setup do
    @agent = ActionAgent::Agent.create!(name: "Issue Agent", provider: "anthropic", model: "claude-haiku-4-5",
                                        instructions: "Help with the backlog.", tools: IssueTools.tool_names + %w[ui])
  end

  test "an answer's interface is the blocks of its render_ui calls, read from the run's trace" do
    run = run_with_spans(
      { "name" => "tool.find_issues", "attributes" => { "tool.input.args" => "{}" } },
      { "name" => "tool.render_ui", "attributes" => { "tool.input.args" => {
        blocks: [ { type: "stats", items: [ { label: "Open", value: 19 } ] }, { type: "form", fields: [] }, "junk" ]
      }.to_json } }
    )

    assert_equal [ { "type" => "stats", "items" => [ { "label" => "Open", "value" => 19 } ] } ], Assistant.ui_blocks(run),
                 "a block type the panel cannot draw is left out, and so is anything that is not a block"
  end

  test "a run with no trace, or arguments that are not JSON, has no interface" do
    assert_empty Assistant.ui_blocks(@agent.agent_runs.create!(input_prompt: "hi", status: :complete, trace_id: SecureRandom.uuid))
    assert_empty Assistant.ui_blocks(run_with_spans({ "name" => "tool.render_ui", "attributes" => { "tool.input.args" => "{not json" } }))
  end

  test "a completed empty generation leaves a visible turn linked to its run" do
    session = {}
    context = Assistant.conversation(@agent, session)
    run = @agent.agent_runs.create!(input_prompt: "Chart the backlog", status: :complete, input_params: { context_id: context.id })

    answer = Assistant.turns(@agent, session).last
    assert_equal run.id, answer.run_id
    assert_equal "The agent returned no visible answer.", answer.content
    assert_empty answer.blocks
  end

  test "blocks are drawn with everything the model wrote escaped, and issue numbers linked" do
    html = render(partial: "shared/ui_blocks", locals: { blocks: [
      { "type" => "table", "columns" => [ "Issue", "<b>Title</b>" ], "rows" => [ [ "#14", "<script>alert(1)</script>" ] ] },
      { "type" => "stats", "items" => [ { "label" => "Open", "value" => 19, "delta" => "+2", "tone" => "x\" onload=\"y" } ] },
      { "type" => "chart", "chart" => "bar", "x" => "component", "series" => [ "count" ],
        "data" => [ { "component" => "auth", "count" => 4 }, { "component" => "api", "count" => 2 } ] },
      { "type" => "choices", "prompt" => "Next?", "options" => [ "Assign #14 to Sofia" ] }
    ] })

    assert_includes html, %(<a href="/issues/14">#14</a>)
    assert_includes html, "&lt;script&gt;alert(1)&lt;/script&gt;"
    assert_not_includes html, "<script>"
    assert_includes html, "ui-tone-neutral"
    assert_includes html, "width: 100.0%"
    assert_includes html, "width: 50.0%"
    assert_select "form[action='/assistant_messages'] input[name=message][value='Assign #14 to Sofia']"
  end

  test "malformed chart rows from a real model show a diagnostic" do
    render partial: "shared/ui_blocks", locals: { blocks: [
      { "type" => "chart", "x" => "component", "series" => ["count"], "data" => [{ "checkout" => 5 }] }
    ] }
    assert_select ".ui-chart-row", count: 0
    assert_select ".ui-callout-warning", /Chart unavailable/
  end

  private

  def run_with_spans(*spans)
    run = @agent.agent_runs.create!(input_prompt: "hi", status: :complete, trace_id: SecureRandom.uuid)
    ActionAgent.trace_model.create!(trace_id: run.trace_id, service_name: "test", environment: "test", timestamp: Time.current,
                                    spans: spans, status: "OK")
    run
  end
end
