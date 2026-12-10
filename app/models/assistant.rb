# The tracker's side of the agent: which dashboard agent the chat panel talks
# to, and the conversation it keeps per browser session.
#
# The agent itself is not defined in this app's code. It is a record built in
# the dashboard (/activeagents), with the tools from app/agent_tools switched
# on there. The panel appears once such an agent exists.
class Assistant
  SLUG = ENV.fetch("TRACKER_AGENT", "issue-agent")
  ISSUE_TOOLS = %w[find_issues search_issues get_issue].freeze

  # The dashboard's Generative UI capability: one tool, render_ui, whose
  # arguments are the interface to draw.
  UI_TOOL = "render_ui"
  UI_BLOCK_TYPES = %w[stat stats table list card callout progress chart choices code].freeze

  Turn = Struct.new(:role, :content, :tools, :blocks, :run_id, :trace_id, keyword_init: true)

  class << self
    # The agent named TRACKER_AGENT (default "issue-agent", what the dashboard
    # calls an agent named "Issue Agent"), else the newest agent that was
    # given a tool for reading issues.
    def agent
      runnable = ActionAgent::Agent.where(status: %i[draft active])
      runnable.find_by(slug: SLUG) ||
        runnable.order(updated_at: :desc).detect { |agent| (Array(agent.tools) & ISSUE_TOOLS).any? }
    end

    # The session's conversation with the agent, started on first use. Runs
    # pinned to it are sent its earlier turns, so "assign that one to Sofia"
    # means what it would mean to a person.
    def conversation(agent, session)
      action = ActionAgent::Agent::DEFAULT_ACTION
      ActionAgent::AgentContext.find_by(id: session[:assistant_context_id], contextable: agent, action_name: action) ||
        ActionAgent::AgentContext.create!(
          contextable: agent,
          agent_name: agent.telemetry_agent_class,
          action_name: action,
          instructions: agent.composed_instructions_for(action)
        ).tap { |context| session[:assistant_context_id] = context.id }
    end

    # The conversation as the panel shows it, built from the agent's runs
    # pinned to this session's conversation: what was asked, what came back,
    # and the tools each answer called. Runs record tool calls the same way
    # for every provider, and an evaluation's replays, which are not pinned,
    # stay out of it.
    def turns(agent, session)
      id = session[:assistant_context_id]
      return [] unless id

      chat_runs(agent).select { |run| run.input_params["context_id"].to_i == id.to_i }.flat_map do |run|
        answer = run.output.presence || run.error_message.presence
        blocks = ui_blocks(run)
        # A capped generation can finish with neither text nor interface.
        answer ||= "The agent returned no visible answer." if blocks.empty?
        [ Turn.new(role: "user", content: run.input_prompt, tools: [], blocks: []),
          Turn.new(role: "assistant", run_id: run.id, trace_id: run.trace_id, content: answer, tools: tools_called(run) - [ UI_TOOL ], blocks: blocks) ]
      end
    end

    # Runs a person started from the chat panel, oldest first.
    def chat_runs(agent)
      agent.agent_runs.where(status: %i[complete failed]).order(:id)
        .select { |run| run.input_params.to_h["context_id"].present? }
    end

    # The interface an answer asked for, as the blocks of its render_ui
    # calls, in order. They are read from the run's trace, where every tool
    # call is recorded with its arguments whatever the provider. Blocks of a
    # type the panel cannot draw are left out.
    def ui_blocks(run)
      trace = ActionAgent.trace_model.find_by(trace_id: run.trace_id) if run.trace_id.present?
      Array(trace&.spans).select { |span| span["name"] == "tool.#{UI_TOOL}" }.flat_map do |span|
        arguments = span.dig("attributes", "tool.input.args")
        arguments = JSON.parse(arguments) if arguments.is_a?(String)
        Array(arguments.to_h["blocks"]).select { |block| block.is_a?(Hash) && UI_BLOCK_TYPES.include?(block["type"]) }
      rescue JSON::ParserError
        []
      end
    end

    def tools_called(run)
      Array(run.output_metadata.to_h["tool_calls"]).map { |call| call.is_a?(Hash) ? call["name"] : call }.compact.uniq
    end
  end
end
