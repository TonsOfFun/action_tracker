# Create the isolated read-only agent used for the recorded finale.
ActionAgent::LocalEvaluationRunner.ensure_available!("codex")
agent = ActionAgent::Agent.find_or_initialize_by(slug: "finale-codex")
agent.update!(name: "Finale Codex", provider: "codex", model: "local", status: :active,
  tools: %w[count_issues_by find_issues get_user ui],
  instructions: Rails.root.join("docs/issue_agent_instructions.md").read)
puts "Prepared #{agent.name}. Start the server with TRACKER_AGENT=#{agent.slug}."
