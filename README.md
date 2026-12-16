# Action Tracker: an issue tracker demo for Active Agent

A small Rails app for showing Active Agent end to end: an ordinary CRUD app
gets an agent, the agent's work shows up as traces, and the conversations
people have with it become an evaluation suite that catches a real gap.

Everything in it is fictional: the team, the backlog, the shop.

- **The app** is a plain issue tracker: issues, comments, filters. No AI.
- **The agent is not in this repository.** You build it by hand in the
  dashboard at `/activeagents` and switch on tools this app declares.
- **The tools** are in `app/agent_tools/`: reading issues and people, and,
  granted separately, changing issues.
- **The chat panel** in the tracker runs that agent for the signed-in
  teammate, and draws what it answers: tables, stats, charts and choice
  buttons, not only text (`app/models/assistant.rb`,
  `app/controllers/assistant_messages_controller.rb`).

The slides for the talk this app was built for are in [`talk/`](talk/).

## Setup

```bash
bundle install
bin/rails db:prepare            # creates the database and seeds the backlog
cp .env.example .env        # add ANTHROPIC_API_KEY
bin/rails server
```

Open <http://localhost:3000>. The tracker works straight away; the chat
panel says there is no agent yet.

The agent can also run through OpenRouter: put `OPENROUTER_API_KEY` in
`.env`, pick the Openrouter provider in the builder and a model such as
`anthropic/claude-sonnet-4.6`.

The app runs on activeagent and actionagent 1.10. The evaluation in part 3
also depends on a judge fix that is not in a release yet (the judge is shown
the tools behind an answer; without it, correct answers read from a tool are
graded as guesses). It is on the `claude/laughing-cray-27f7lh` branch of
activeagents/activeagent. Until it ships, run against a checkout of that
branch:

```bash
ACTIVEAGENT_PATH=../activeagent bundle install
ACTIVEAGENT_PATH=../activeagent bin/rails server
```

No key to hand? `bin/rehearse` runs the same app against a scripted stand-in
for the model (`script/rehearsal_provider.rb`), with no network. It answers
a handful of phrasings in plain text, with no interface, so it is for
checking that the app and the dashboard are wired up, and a fallback if the
network fails. The runbook below was rehearsed on real models through
OpenRouter; what it says about answers, timings and failures comes from
those runs.

## The demo, in four parts

### 1. The app, then an agent for it (about 6 minutes)

1. Show the tracker: the list, a filter, an issue, a comment. Point out #1
   and #2 (the same gift card crash, reported twice) and #14 (high priority,
   nobody on it).
2. Show `app/agent_tools/issue_tools.rb`: one model, the columns an agent may
   filter on and read back, and one hand-written `search_issues`.
3. Open **Agents ↗**, then **New Agent**.
   - Name: `Issue Agent`. The chat panel looks for that name.
   - Provider and model: `claude-sonnet-4-6` on Anthropic, or
     `anthropic/claude-sonnet-4.6` on Openrouter. See "Choosing the model"
     below before changing it.
4. **Configure.** The builder starts on the Terminal preset, so switch off
   **Terminal**, **Code** and the **GitHub** instructions. Switch on
   `find_issues`, `count_issues`, `get_issue`, `search_issues`, `find_users`,
   `get_user` and **Generative UI**. The agent gets exactly what you switch
   on here and nothing else. Leave `create_issue`, `update_issue`
   and `add_comment` off: that is the point of part 3.
5. Paste `docs/issue_agent_instructions.md` into **System Instructions**,
   continue, **Create Agent**.
6. Back in the tracker, reload. The panel is there. Ask, in this order:
   - `What's urgent right now?` (a table)
   - `Is there already an issue about gift cards?` (a table)
   - `Break down the open issues by component` (a bar chart)
   - `Assign #14 to whoever owns auth`

   Two beats to land. The chart looks right and is not: add up its bars and
   compare with the Open count on the page behind it. In rehearsal it showed
   17 or 18 of the 19 open issues, because the agent asked for one count per
   component and never asked about issues with no component. Say nothing
   more yet. Then the last message: the agent finds the owner and says it
   has no tool for changing issues.

   The interface is the dashboard's **Generative UI** capability: the agent
   calls a `render_ui` tool with blocks to draw, and the panel draws them
   (`app/views/shared/_ui_blocks.html.erb`). Issue numbers in it are links.

### 2. What it did (about 4 minutes)

1. **Traces**: one row per message. Expand the "Break down" trace first:
   six `count_issues` calls, one per component, then `render_ui` with the
   chart. That is where the wrong total came from, and what it cost. Then
   the "Assign #14" trace: the prompt
   span, the model call, `tool.find_users` with its input and output, tokens
   and cost.
2. On the same trace, read the efficiency numbers out loud: input tokens,
   the context pressure bar, the cost, and model time against tool time.
   `find_issues` returns every issue's description, which is a large
   part of each tool result. That sets up the slide on what
   traces tell you to cut.
3. **Interactions**: the same four turns as a conversation.
4. Optional: **Run Agents** runs the same agent from the dashboard, with the
   conversation editable.

### 3. Evaluate it on what people asked (about 6 minutes)

1. In a terminal:

   ```bash
   bin/rails tracker:evals:from_conversations
   ```

   Every message someone sent the agent becomes a scenario in an evaluation
   called *Real conversations*. Where the agent answered by calling tools,
   those tools are the scenario's expectation
   (`app/models/conversation_scenarios.rb`).
2. **Evaluations** → *Real conversations* → **Edit scenarios**. Each line is
   a message and the tools its answer called. The trace recorded what the
   agent did; here you say what it should have done. Change two lines:

   ```text
   Assign #14 to whoever owns auth | tools: update_issue | key: chat-...
   Break down the open issues by component | tools: count_issues_by | key: chat-...
   ```

   The first names a tool the agent was not given. The second names one
   that does not exist yet: a single call that counts by group. **Save
   scenarios**.
3. **Run 4 scenarios**. Each scenario is replayed through the agent and
   judged. Those two fail, by rule, every time. The report opens on a
   sentence ("1 of 4 replays passed" in rehearsal). Under **What we found**,
   one finding says the agent could not assign and suggests `update_issue`,
   and one says it skipped a tool it was expected to use and describes the
   missing `count_issues_by` tool. Open that scenario's row to see its own
   page: what a pass needs, and `count_issues` called six times. The first is a setting; the second is code, and
   is part 4.
4. **Agents** → *Issue Agent* → the **Tools** tab. Click the `update_issue`
   row to switch it on, then **Save Changes**. (The Approval column on the
   same row is where a tool can be held for a person to approve each call.)
5. Run `bin/rails tracker:reset` in the terminal, then **Run 4 scenarios**
   again. Read the **Run comparison** card: the pass rate against run #1,
   what is newly passing and newly failing, and the agent's version before
   and after. In rehearsal it went from 25% to 75%, two newly passing. In the tracker, #14 now belongs to Sofia, with a *via agent* comment
   saying why.
6. If there is time and a second key: type another model into the models
   field (`gpt-4o-mini`) and run once more to compare the two.

Do not skip the edit in step 2. A stated expectation is a rule, and gives
the same result on every run. The other two scenarios are graded by a judge
model, and judges are noisy: in rehearsal the same answer passed on one run
and failed the next, once for adding a Status column the instructions did
not ask for. Read out what the judge says; build the story on the rules.

A replay is a real run: once `update_issue` is granted, a replay really
assigns #14, and the next replay finds it assigned and does nothing. Run
`bin/rails tracker:reset` before every run of the suite.

### 4. Improve it, and open the pull request (about 3 minutes on stage)

Part 3 fixed what the agent was not allowed to do. This part fixes what it
did badly: the breakdown that looked right and was wrong. The fix is code,
so the dashboard writes it in a copy of this repository, proves it against
the same suite, and opens a pull request.

What was measured in rehearsal, asking "Break down the open issues by
component" three times per row on real models:

| | Chart total (19 open) | Tool calls | Time |
|---|---|---|---|
| Claude Sonnet 4.6, as built | 17, three times | 7 | about 7 s |
| Claude Haiku 5.5, as built | no chart, three times | 25 to 33 | 15 to 25 s |
| Claude Sonnet 4.6, with `count_issues_by` | 19, three times | 2 | about 6 s |
| Claude Haiku 5.5, with `count_issues_by` | 19, three times | 3 | about 3 s |

So one small tool makes the answer correct, and makes the cheaper, faster
model good enough for this question. Measure again on the day's model.

**Before the talk** (the slow steps, done once and left ready):

1. **Projects** → **New Project** → pick this repository. The dashboard
   clones it and boots a second copy of the app beside itself: a checkout
   sandbox. The first boot runs `bundle install`.
2. On the report, the `count_issues_by` finding has a **Draft PR** link:
   it offers a coding agent, a checkout and verification against the
   suite. Or start a Claude Code session in the sandbox and ask for it:

   > Add a count_issues_by tool to app/agent_tools/issue_tools.rb: it takes
   > group_by (status, priority, component or assignee_id) and an optional
   > status, counts in the database, and returns every group with its
   > count, including the group with no value. Add a test.

3. **Evaluations** → *Real conversations*. Next to the models field, choose
   the sandbox under **Run against sandbox**, then **Run 4 scenarios**. Every
   replay calls the tools in the copy, which has its own database. Leave
   the finished run and the sandbox open in two tabs.

**On stage** (the quick steps):

4. Show the finished coding session and its diff: what was asked, what
   changed.
5. Show the run against the sandbox beside the one before it: the breakdown
   scenario passes, with two tool calls where there were seven.
6. On the sandbox, **Open draft PR**: review the diff, publish. Switch to
   GitHub and show the pull request.
7. If there is time: type a cheaper model into the models field and run
   against the sandbox again. This is the model lever from the slides.

Close any pull request left over from a rehearsal first, so the one opened on
stage is the only one.

If the coding session misbehaves on the day, the branch `count-issues-by`
holds the same change, already written and tested. Start the sandbox from
that branch and carry on from step 3.

Steps 1, 2 and 6 follow the dashboard's documentation and have not been
rehearsed end to end in this repository: walk through them before the day.

One-time setup for this part:

- A GitHub OAuth app (github.com/settings/developers) with the callback URL
  `http://localhost:3000/activeagents/api/github_connection/callback`; put
  its id and secret in `.env` as `GITHUB_CLIENT_ID` and
  `GITHUB_CLIENT_SECRET`, then connect under Settings → Integrations.
- Claude Code installed and signed in on this machine (`claude /login`).
- **Projects** → **New Project** shows a checklist of anything still missing.

Only run this on your own machine: a local sandbox runs the checkout's code
as your user.

A second saving, if you want one: most of each request is tool definitions,
sent on every call. The branch `lean-issue-lists` drops three unused filters
and the issue description from list results, which took the tool schemas
from 12,302 bytes to 8,569. It predates the Generative UI work and would
need bringing up to date before use.

For the optional dashboard finale after part 4, see the [rehearsal and stage cue](docs/spikes/generative-ui/README.md).

## Credit and answer length

With no cap on answer length, OpenRouter prices a request at the model's
maximum (65,536 tokens for Claude Sonnet 4.6) and refuses it with a 402 if
the account cannot afford that, whatever the key's own limit says. In
rehearsal this stopped every answer when the balance fell under a dollar,
and the chat panel showed only "The agent could not answer". Top the account
up before the talk. `bin/rails tracker:agent` caps answers at 4,000 tokens;
an agent built by hand in the dashboard has no cap unless you set one.

## Choosing the model

Rehearsed through OpenRouter, five questions twice per model:

- **Claude Sonnet 4.6** drew interface for every question that called for
  it, and always wrote a sentence. Five to eight seconds an answer. The
  default here. It is not perfectly steady: on one later run the breakdown
  question took 27 tool calls and 22 seconds and drew no chart, which makes
  the same point as the wrong total but takes longer to watch.
- **Claude Haiku 5.5** drew as reliably and answered in three to nine
  seconds, but without `count_issues_by` it took 25 or more tool calls on
  the breakdown question and drew no chart.
- **Claude Haiku 4.5** was the fastest, at two to four seconds, and drew
  interface for about a third of the questions.

The Anthropic model id `claude-sonnet-4-6` was not exercised directly, only
its OpenRouter equivalent: check it against your account.

## Sending traces to a hosted workspace

By default traces are stored in this app's database and read in the dashboard
mounted at `/activeagents`. To show the same traces arriving in a hosted
workspace on [activeagents.ai](https://activeagents.ai), put an API key from
that workspace (Settings → API Keys) in `.env` and restart:

```bash
ACTIVEAGENTS_API_KEY=aa_...
```

Every message sent to the agent is then also reported to the workspace, with
its model call and tool calls. The mounted dashboard keeps its own copy, so
the local demo is unaffected. This was checked against a local stand-in for
the collector, not against the hosted service itself.

## Between rehearsals

| Command | What it does |
|---|---|
| `bin/rails tracker:reset` | Puts people, issues and comments back to the seeded backlog. Dashboard data is kept |
| `bin/rails tracker:forget` | Clears everything the dashboard recorded: agents, conversations, traces, evaluations |
| `bin/rails tracker:agent` | Creates the Issue Agent as step 3 to 5 would, read-only. `WRITES=1` grants the tools that change issues |
| `bin/rails test` | The tools and the conversation-to-scenario conversion, tested without a model |

For a clean stage: `bin/rails tracker:forget tracker:reset`, then build the agent
live. If the builder misbehaves on the day, `bin/rails tracker:agent` gets you
to step 6 in one command.

## Before the day

- Run the whole thing twice with the real key, on the machine and the model
  you will present with. Note how long each answer takes.
- Decide what you do if the venue network fails. `bin/rehearse` is the
  fallback; say on stage that it is scripted.
- The first evaluation run is the slowest step: four replays and their
  judging. Have something to say while it runs.
- Make the browser font bigger than feels reasonable.

## How it is wired

- `config/initializers/action_agent.rb` names the tool classes the agent
  editor offers, and turns on local checkout sandboxes for part 4.
- `config/active_agent.yml` configures the providers and stores traces in
  this app's database, where the mounted dashboard reads them.
- The framework and the dashboard are two gems, `activeagent` and
  `actionagent`. Adding them to an app of your own is those two lines in the
  `Gemfile`, then `bin/rails generate active_agent:install` and
  `bin/rails generate action_agent:install`.
