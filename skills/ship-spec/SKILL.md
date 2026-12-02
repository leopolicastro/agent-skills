---
name: ship-spec
description: Take a SPEC written by `slice` from preparatory refactor through TDD, a five-lens review with fixes, verification against the running app, and a draft PR — each step in a fresh subagent that never saw the one before, committing after every step. Use when the user says "ship this SPEC", "ship docs/specs/<slug>.md", or wants a scoped SPEC built and opened as a draft PR without watching each step.
---

> Adapted from the `ship` skill in thoughtbot's MIT-licensed
> [the-process](https://github.com/thoughtbot/the-process) at `b07b35e` — see
> [LICENSE](./LICENSE). Rewritten to run as subagents dispatched by the current
> session instead of a Claude Code workflow script.

# Ship a SPEC

`slice` gives you a SPEC. This runs the rest of the chain against it:

```
Prepare  --> Implement --> Review --> Verify --> Open
  prep        tdd          5 lenses    real app   draft PR
  refactor                 + fix       + shots    + check
```

Nobody has to be watching. The draft PR, or the halt report, is what the user comes
back to.

Each step runs in a subagent that never saw the one before it. That's the whole
point — a session that just wrote the code is the worst possible reviewer of it, and
a session that watched the review happen writes a description that defends the
review instead of the change.

## You are the coordinator

This session dispatches, tracks state, and halts. It does not read the code, edit it,
or run the suite. The moment it does, it becomes the session that knows how the code
was written, and every later step inherits that bias through the prompts you write.
What you know about the change comes from the step reports, and nothing else.

Every step goes to a fresh subagent through your harness's subagent tool:

- **Write-capable** steps use a general agent (`general` in OpenCode,
  `general-purpose` in Claude Code).
- **The five review lenses** use a read-only exploration agent (`explore` in
  OpenCode, `Explore` in Claude Code).

`references/steps.md` holds the prompt for every step and the report each one returns.
Read it before the first dispatch and copy each prompt from it, filling in the
`{placeholders}`; don't rewrite a prompt from memory. Every prompt names the skill a
step should follow and that skill's `SKILL.md` path. The other skills sit beside this
one, so their paths are this skill's directory's parent plus their name. A subagent
that can't load skills by name reads the file instead.

**Do all the fan-out here.** A subagent may have no way to spawn its own subagents,
so never hand one a step that needs them. The five review lenses are dispatched from
this session, in one message. `preparatory-refactor`'s own recon fan-out falls back to
the timeboxed skim its `SKILL.md` already sanctions, and its report says so rather than
letting a skim read as a sweep.

No subagent tool at all? Stop before starting and say so. Running every step in this
one session is the failure the skill exists to prevent; the user can run the skills
by hand in fresh sessions instead.

## Before the first dispatch

- **A SPEC path.** No path? Ask for one. Every step after Prepare measures itself
  against its acceptance criteria, and the chain has nothing to aim at otherwise.
  Read the SPEC yourself — that's the one file you do read — to confirm it has
  acceptance criteria.
- **A branch.** On the repository's default branch? Create a branch named for the
  SPEC's slug and switch to it. Open can't open a PR from the base branch.
- **A clean tree.** `git status --porcelain`. Anything uncommitted besides the SPEC
  is someone else's work, and the review would read it as this change: halt before
  starting and name the files.
- **The standards.** List the paths of the agent instruction files that govern this
  repo: the global one your harness loads, if it exists (`~/.config/opencode/AGENTS.md`
  in OpenCode, `~/.claude/CLAUDE.md` in Claude Code), and the project's `AGENTS.md`, or
  its `CLAUDE.md` where there's no `AGENTS.md`. Every step that writes or proposes code
  gets these paths through the `[STANDARDS]` block in `references/steps.md`. Don't
  count on a subagent inheriting the instructions you were given: some harnesses pass
  them on and some don't. Passing the paths costs nothing either way. Don't summarize
  the files yourself; the steps read them.

Keep a running record as you go — the SPEC path, the suite's last reported state, the
step reports, the screenshots, and each step's `afterward` lines (assumptions,
surprises, what it's unsure of). Every halt hands all of it back.

## Where it stops

A halt is where the user picks the work up by hand, and the reports are all they get,
so every halt carries every report so far.

- **Prepare** — the refactor agent stopped, or left the suite red. A
  behavior-preserving move that breaks tests broke the one thing it promised.
- **Implement** — any of `tdd`'s own stops: a test command it can't resolve, or the
  scope gate's escalation rung. Those are the user's to answer, and starting anyway is
  how a run decides one on their behalf and calls it progress.
- **Review** — no base branch resolved, an empty diff, or a diff past 1500 lines. All
  three would otherwise produce a clean-looking review of nothing: five agents handed
  an empty file go find something in the neighboring code, and five handed 2000 lines
  review the front of it and say nothing about stopping.

A subagent that returns nothing, or returns without its report, halts wherever it
died, and says so as a dead agent — not as a finding about the repo. "The
preparatory-refactor agent returned nothing" is true; "no move cleared the bar" would
be a claim about the repo from a run where nobody looked at it.

## When it finishes

Give the user a tl;dr: what happened and what needs them. The PR holds the rest.

Four lines, in this order, in plain words. One sentence each, under 25 words; detail
belongs in the PR.

```
Draft PR: https://github.com/acme/billing/pull/42
Built: invoices are due 30 days after issue, overdue the day after.
Checked: tests green. Called Invoice#overdue? on a sample invoice; got true.
Needs you: nobody ran the app. 2 screenshots in /tmp/ship-screenshots/, not on the PR.
```

- **Draft PR** — the URL. None means it never opened: say why.
- **Built** — the SPEC's criteria that got built, one line. Add any left unbuilt as
  "not built: …".
- **Checked** — the suite first; red means the branch is red, whatever else the run
  says. Then how Verify checked the criteria outside the tests, or that nobody did.
- **Needs you** — only what applies, comma-separated: a red suite, unbuilt criteria,
  review findings left for the author, lenses that never ran, an app nobody drove,
  screenshots to attach (local paths; nothing uploads them), and a description nobody
  checked. Nothing applies? "Needs you: nothing."

PR not opened? After the four lines, hand over the title, body, and notes (as
`path:line` bullets), each in its own fenced block under a bold label, ready to paste.
Copy each note whole, down to the line naming the model that wrote it. Fence notes
with `~~~`, since a note's drawing has its own ```.

Then at most three `afterward` lines a reviewer should know before merging: open
questions first, then assumptions. Quote them and label each by step. Don't add your
own; you didn't do the work. If you dropped any, say how many, so the user can ask.

A halted run leads with where it stopped and the decision that unblocks it:

```
Stopped at Implement: criterion 2 calls Ledgerly's API with a key.
You decide: where the key lives, what happens when the call fails.
Committed so far: due dates (criterion 1), suite green.
```

The PR gets line notes, never a summary comment. What's still owed goes in "Needs
you", to the user, not to reviewers.

## Where it deviates from the skills

Each deviation exists because nobody is watching the run:

- `preparatory-refactor` identifies and refuses to edit. Kept — a second agent makes
  the move, so the one proposing it isn't the one defending it.
- `tdd` and `prove-it-works` leave committing to the user. Overridden; every step
  commits through `commit`, because the next step diffs against what the last one
  left, and Open never saw the sessions that wrote the code. The commit messages are
  its only record of why. The SPEC and the run's own artifacts (screenshots, captured
  diffs, notes) never go in a commit.
- `multi-lens-review` refuses to apply findings unasked. Overridden for what it files
  under Defects and Compatibility — the two that cost something the moment this ships,
  which is why its own synthesis sorts them first. Conventions, Domains, and Fidelity
  are judgment calls, so they stay for the author.

The gate for applying a finding is its heading, not its score. Confidence is the
wrong axis: the review sorts defects by consequence precisely because a confidence-95
off-by-one in a log line matters less than a confidence-82 unbounded delete.

## What stays outside

Everything before the SPEC — `domain-model`, `slice`, and the `understand`, `eli5`,
and `rubber-duck` passes the user makes over what they produce. Those are the steps
where the user does the thinking, and handing them to a fleet of agents defeats why
they ran them.

Verify is the weak link. It screenshots what it can, but nothing uploads the images,
since `gh` can't attach them to a PR. Treat its report as "the app started and the
criteria appear to hold," and say so in "Needs you" when it matters.
