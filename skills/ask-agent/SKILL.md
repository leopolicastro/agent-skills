---
name: ask-agent
description: Recommend the best way to have the coding agent do something — a sharper prompt, a line in AGENTS.md or CLAUDE.md, a skill, a command, a subagent, a formatter, hook, or plugin, an MCP server, or a headless run — checked against the current docs for the harness you're running in (OpenCode or Claude Code), then write the prompt and run it once approved. Use when someone asks how they should prompt you, what the best way to ask for something is, or which agent feature fits a job, even if they don't name a feature.
---

> Adapted from the `ask-claude` skill in thoughtbot's MIT-licensed
> [the-process](https://github.com/thoughtbot/the-process) at `b07b35e` — see
> [LICENSE](./LICENSE). Rewritten to work in OpenCode as well as Claude Code.

# Ask the agent

Two questions sound different and are the same question: how should I ask the agent
to do this?

- "Users can't sign up." The answer is a way of working (reproduce first, plan or
  don't, what proves it's fixed) and a prompt that says it.
- "Run rubocop after every edit." The answer is a feature. A line in `AGENTS.md`
  gets followed most of the time. A formatter or hook runs every time. Picking wrong
  means it quietly doesn't happen.

Either way, end with a prompt the user approves before anything runs.

```
task
  |
  v
1. look ...... the code, the harness, and the setup the task touches
2. read ...... the docs that apply, fetched now
3. ask ....... only what neither can tell you
4. recommend . the approach, why, and the prompt, shown for approval
5. run ....... here, as written
```

Two ways this fails. The answer comes from memory, and recommends a feature that's
been renamed, or misses the one released last month that fits better. Or the prompt
restates the task in more words and adds nothing the agent couldn't have guessed.

## 1. Look

The task is whatever came with the request, or ask for one.

**Which harness.** Your system prompt or environment usually says (OpenCode, Claude
Code). The answer depends on it — the same job is a formatter setting in one and a
hook in the other — so if you can't tell, ask. Another harness: say this skill only
knows where OpenCode's and Claude Code's docs live, ask for its docs URL, and carry on
with the same steps.

**The code.** Skim the README, the routes, the area the task names, recent commits
there. You're looking for what the prompt can point at: the file that handles it, the
pattern to copy, the test that covers it, the command that checks it. A prompt that
names `app/controllers/registrations_controller.rb` beats one that says "the sign-up
code".

**What's already set up**, because an installed skill that already does the job beats
writing a new one, and a formatter or hook that already exists changes the answer:

- OpenCode: `AGENTS.md` files (the global one in `~/.config/opencode/`, then the
  project's), `opencode.json` / `opencode.jsonc` (global and project), and the
  `.opencode/` directory's `agents/`, `commands/`, `plugins/`, and `skills/`. Skills
  are also discovered in `~/.agents/skills`, `~/.claude/skills`, `.agents/skills`, and
  `.claude/skills`.
- Claude Code: `CLAUDE.md` files, `.claude/settings.json` (hooks live here), and
  `.claude/skills/`, `.claude/agents/`, `.claude/commands/`, plus installed plugins.
- Either: the skills listed in your own context right now.

Stay in the repo and the harness setup. Don't search Slack, email, or other connected
tools for context. Those hold the user's own messages, and a guess built from an old
post reads like a fact. If you need something from there, ask.

## 2. Read the docs

Agent features change month to month, so don't recommend from memory. Start at the
running harness's index, pick the pages that bear on this task, and read them. Two to
five pages is usually enough.

**OpenCode.** If an `opencode` skill is installed, load it first — it's the harness's
own reference. Then the index, `https://opencode.ai/docs/llms.txt`. Every page also
has a Markdown version at the same URL plus `.md`. The pages most tasks touch:

- `instructions` — `AGENTS.md`: what it's for, where each file applies.
- `skills`, `commands`, `agents` — reusable procedures, reusable prompts, and
  subagents with their own model and permissions.
- `formatters` — commands that run on every file the agent edits. Check here before
  reaching for a plugin.
- `plugins` and `build/plugins` — code that runs inside OpenCode, for everything
  else that must happen every time.
- `permissions`, `tools`, `mcp-servers`, `config`.
- `cli` — `opencode run` for scripts and CI; `build/sdk` to drive it from code.

**Claude Code.** The index is `https://code.claude.com/docs/llms.txt` (Claude Code
and the Agent SDK: skills, hooks, subagents, permission modes, MCP, headless runs,
settings). Pages that have been worth reading for most tasks: `best-practices.md`,
`features-overview.md`, and `hooks-guide.md` when the task says "every time", under
`https://code.claude.com/docs/en/`. Confirm each against the index first, since pages
move.

**Writing a prompt for something else** — a system prompt, a subagent, an API call —
read the model provider's prompting guide too. For Claude models that's indexed at
`https://platform.claude.com/llms.txt`.

**Check that what came back is the docs.** A corporate web filter, an SSO wall, or a
login page can answer with a 200 and a page that isn't documentation. Skim for the
page you asked for before you lean on it. Blocked or failed? Say so, and label
anything you then say from memory as from memory.

Keep the URL of each page you lean on.

## 3. Ask

Ask in one turn, only what the code and docs can't answer:

- **What's happening.** Who, what they see, since when. Pasted errors, tickets, logs
  beat a description. "Some users" is a clue: which ones?
- **What should happen.** Code shows what it does, never what it should.
- **What done looks like.** Diagnose and report, or fix? A fix they'll ship, or a
  spike to estimate from? For a feature: just me, or the whole team via git?

"Don't know" is a fine answer. It goes in the prompt as an unknown.

## 4. Recommend

Lead with the approach, then the prompt that carries it out. In OpenCode:

````
**Approach:** turn on OpenCode's built-in `rubocop` formatter in the project's
opencode.jsonc.

**Why:** "OpenCode can format files after its `write`, `edit`, or `patch` tools
change them." rubocop is a built-in, so this is one line of config, not a plugin.
https://opencode.ai/docs/formatters

**Not:**
- AGENTS.md line: followed most of the time, not every time.
- A plugin: code to maintain for something the config already does.

```
Enable OpenCode's built-in formatters in the project's opencode.jsonc
("formatter": true), committed so the team gets it. Read
https://opencode.ai/docs/formatters.md first to confirm the rubocop built-in's
requirements and how to override its command if we need `bundle exec`.

Done when: editing app/models/user.rb with a fixable style offense leaves the file
corrected with no extra prompt. Show the config diff and the before/after of that
file.
```

Change anything, or run it?
````

The same request in Claude Code gets a different answer — a `PostToolUse` hook in
`.claude/settings.json` that runs rubocop on the edited file — because that's where
its docs put "every time". Recommend for the harness you're in, and say so when the
answer would differ elsewhere and the team uses both.

The **Why** quotes or points at the doc, so the user can check it. **Not** names the
one or two alternatives they'd likely reach for, and what's wrong with each. Skip it
when nothing else was close.

The best answer isn't always an agent feature. "Post a ticket digest every morning"
might be a background job in the app, if the app already has a scheduler, a Slack
client, and an LLM gem. That version gets code review, tests, and error tracking,
and doesn't stop when one person's account does. Weigh plain code alongside the
harness's features and pick whichever fits; the docs tell you what the agent can do,
not whether it should.

For a coding task the approach is how to work, and the prompt carries most of the
weight. Write it the way you'd brief a sharp colleague who's never seen this app.
Use only the parts that earn their place:

- **The ask, said outright.** "Find out why and fix it" and "find out why, change
  nothing" get different work. Say which.
- **What we know, and from whom.** The user's words, pasted evidence, and a source
  on each claim: user, ticket, unverified. The agent weighs a guess and a log line
  differently only if it can tell them apart.
- **Where to look.** Files, routes, commits you found in step 1, with paths.
- **The why behind each constraint.** "Don't touch the Google credentials, they're
  shared with the mobile app" gets followed more sensibly than "NEVER touch
  credentials". Skip ALL-CAPS; it makes agents overreact.
- **How to work, when the task needs it.** Bug: reproduce before fixing, with a
  failing test. Unclear approach or many files: plan first (the harness's plan mode
  or plan agent, if it has one). Broad reading: subagents, each with a narrow
  question. Diff you could describe in one sentence: none of this.
- **Out of scope.** What not to touch, what not to add. Agents widen tasks on their
  own.
- **Done when.** A check that runs, named exactly: `bin/rspec
  spec/requests/auth_callbacks_spec.rb` passes, not "the spec passes". Use the
  project's own test command from step 1. Then what to report: the cause in a line,
  the command and its output as proof, what changed, what it couldn't check.
- **Can't reach.** Production data, error trackers, third-party dashboards. Say so,
  so a finding from development isn't read as one from production.

Say what to do, not only what to avoid. Plain prose and short lists; wrap pasted
material in tags like `<ticket>` so it's clearly data.

If another skill fits better, that's the approach: `slice` for a feature that isn't
scoped yet, `domain-model` when the business process itself is unclear, `tdd` for a
behavior change that's already scoped, `prove-it-works` when the question is whether
something works.

Then stop. Don't run a prompt they haven't seen. A wrong assumption costs a sentence
to fix now and an hour of work later.

## 5. Run it

On approval, do what the prompt says, here, as if they'd typed it. Edits: revise,
show it again.

If it'd go better elsewhere, say so and let them pick: a fresh session for a big
task, a plan-first pass for an unclear one, `opencode run` or Claude Code's headless
mode for CI. The prompt stands on its own, so it can be pasted there as is.
