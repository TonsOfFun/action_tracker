require "test_helper"

class TriageDashboardTest < ActionDispatch::IntegrationTest
  test "the dashboard directs the presenter to the builder until an agent exists" do
    get dashboard_path
    assert_response :success
    assert_select ".triage-dashboard .assistant-missing a[href='/activeagents']"
    assert_select ".assistant-missing", count: 1
  end

  test "the dashboard offers one editable prompt and an independent open count" do
    ActionAgent::Agent.create!(name: "Issue Agent", provider: "ollama", model: "qwen3:4b",
                               instructions: "Help with the backlog.", tools: %w[count_issues_by ui])
    get dashboard_path
    assert_response :success
    assert_select "h1", "Triage dashboard"
    assert_select ".assistant", count: 1
    assert_select "form[action='/assistant_messages'] textarea", text: DashboardsController::PROMPT
    assert_select "a[href=?]", issues_path(status: "open"), text: /#{Issue.where(status: "open").count} open issue/
    get root_path
    assert_select "a[href=?]", dashboard_path
    assert_select ".assistant textarea", text: ""
  end
end
