# ship-spec's step prompts

Copy each prompt into the subagent tool as written, replacing every `{placeholder}`.
Paste the shared blocks below wherever a prompt names them in capitals, e.g.
`[COMMIT]`. Nothing in braces or brackets should reach a subagent.

Every prompt ends by asking for a fenced `json` block holding the step's report. A
reply without one, or one that won't parse, counts as a dead agent for that step.

## Shared blocks

**[CONTEXT]**

```
You are one step of an unattended run. Nobody is watching and nobody can answer a
question. The repository is {repo root}. The SPEC this run builds is {spec path}.
Skills live in {skills dir}; load a skill by name if you can, otherwise read
{skills dir}/<name>/SKILL.md and follow it.
```

**[ARTIFACTS]**

```
The SPEC ({spec path}) and anything made to report on the work, like screenshots,
captured diffs, notes, HTML pages and logs, stay out of every commit. If they are
untracked, leave them untracked.
```

**[COMMIT]**

```
Then follow the `commit` skill. Commit only what this step produced. [ARTIFACTS]
Later steps read these messages instead of the sessions that wrote the code, so
each message should state what the change does, what it does not cover, and
anything left unverified.
```

**[NO_NESTING]**

```
Don't spawn subagents, even if you can. Where the skill says to dispatch them,
follow its own stated fallback and say in your report that you did, so nobody
reads a timeboxed skim as a full sweep.
```

**[STANDARDS]** — in every step that writes or proposes code:

```
Before you propose or change any code, read these agent instructions and follow
them:
{instruction file paths, one per line}
Also read any AGENTS.md (or CLAUDE.md, in a directory with no AGENTS.md) between
the repository root and the files you'll touch. Where they say to use a skill
for this language or this kind of code — `sandi-metz-design` for
object-oriented code, say, or `idiomatic-ruby-and-rails` for Ruby — load it
before your first edit and apply it. Where they conflict with the skill this
step follows, the instructions win, except for the deviations this prompt
states. Say in your report which skills you loaded for this, or that none
applied.
```

**[AFTERWARD]**

```
Also fill `assumptions`, `surprises` and `unsure`, one short line each, all about
the change and the repo: what this step took as given that neither the SPEC nor the
code confirms, what in the repo turned out different from what the SPEC or code
suggested, and what is still unconfirmed. Empty lists are a real answer.
```

**[REPORT]** — followed by the step's fields:

```
End your reply with one fenced ```json block holding exactly these fields, and
nothing after it:
```

---

## 1. Prepare: identify

General agent. It edits nothing in the repo, but may write its sketch to a temp file.

```
[CONTEXT]

Follow the `preparatory-refactor` skill with the SPEC as the feature.

[NO_NESTING]

[STANDARDS] The moves you propose have to be ones those instructions and skills
would accept.

The skill is right that you identify and do not edit. Change nothing in the
repository. Nobody is watching this run, so there is no one to show the naive
diff to — write it, use it, and fold what it proves into the report.

Return the report verbatim in `report`, and the moves you would defend. A move is
a refactor to make. When the skill says no preparation is needed, `moves` is
empty — "no refactor" is the absence of a move, never a move of its own. Put the
command that runs the tests covering the site in `testCommand`. [AFTERWARD]

[REPORT]
{"report": "...", "moves": [{"move": "...", "confidence": 0}],
 "testCommand": "...", "assumptions": [], "surprises": [], "unsure": []}
```

Then: no report means halt at Prepare ("the preparatory-refactor agent returned
nothing — the repo was never assessed"). Keep only moves with confidence 80 or more.
None left? Log "no preparatory move cleared the bar" and go to Implement.

## 1b. Prepare: refactor

General agent. Only when at least one move cleared the bar.

```
[CONTEXT]

Make this behavior-preserving refactor. It was proposed by a session that could
not edit code, and you are not that session — if the move turns out not to be
behavior-preserving once you are in the files, stop and say so rather than
reshaping it into something that is. Set `made` false and name the reason;
stopping is a real result here and the run records it.

If the report below proposes no refactor at all — it says to skip preparation
and go straight to the feature — set `nothingProposed` true, `made` false, and
change nothing. A move you judged unsafe is a stop, not this.

{the identify step's report, verbatim}

[STANDARDS]

The suite that covers the site: {testCommand, or "find it yourself"}. It passes
now and passes after, unchanged. A move that needs a new test is the feature, not
preparation — stop there. Paste the suite's summary line before and after.

[COMMIT] [AFTERWARD]

[REPORT]
{"report": "...", "made": true, "nothingProposed": false, "movesMade": ["..."],
 "stopReason": "...", "suiteGreen": true,
 "assumptions": [], "surprises": [], "unsure": []}
```

Then, in order: no report — halt ("the refactor agent died; the tree may hold a
partial refactor, so check it before rerunning"). `suiteGreen` false — halt ("the
suite is red after a refactor that was supposed to be behavior-preserving"). Nothing
proposed and nothing made — go on to Implement. `made` false — halt with its
`stopReason`.

## 2. Implement

General agent.

```
[CONTEXT]

Follow the `tdd` skill to build the SPEC. Its acceptance criteria are the whole
scope, and seed the test list.

[STANDARDS] `tdd` reads the project's standards in its Step 1 too; the paths
above make sure it finds the global ones.

One deviation from the skill, and only one: it leaves committing to the user.
Commit instead — a later step diffs against what you left. [COMMIT]

[AFTERWARD]

Its stops still hold. Nobody is watching this run, so a stop you cannot resolve
alone is a stop: set `stopped` and name what you would have asked. Do not decide
a scope question by starting. List any acceptance criterion you did not build in
`criteriaUnbuilt`, quoted.

`suiteGreen` is the one machine-checkable fact this whole chain produces. Report it
honestly, including a failure in code you never touched — say so in the report,
but do not round it up to true.

[REPORT]
{"report": "...", "stopped": false, "stopReason": "...", "criteriaUnbuilt": [],
 "suiteGreen": true, "assumptions": [], "surprises": [], "unsure": []}
```

Then: no report — halt ("the implementation agent returned nothing"). `stopped` —
halt with its `stopReason`. Criteria unbuilt — log that the review and PR cover a
partial SPEC, and go on.

## 3a. Review: fix the target

General agent, because capturing the diff stages untracked files and unstages them.

```
[CONTEXT]

Follow the `multi-lens-review` skill, then carry out step 1 only — fix the target.
Stop before the intent step and before dispatch; five reviewers run after you and
they need the diff you capture.

The target is the working tree against its base. Capture the diff to a temp file
exactly as the skill says, including the staging dance for untracked files. Leave
the SPEC out of the diff with ':!{spec path}'; it is what the change is measured
against, not part of it.

The skill tells you to ask when the base will not resolve. Nobody is here to ask,
and the failure it warns about is silent — the substitution collapses `git diff
$base` into unstaged changes only, which is empty on a tree where every step has
committed. So if the base ladder comes back empty, set `baseUnresolved` and stop
rather than proceeding on a bare diff.

Report `lines` as the length of the captured diff. Return the review skill's own
absolute directory in `skillDir`.

[REPORT]
{"diffPath": "...", "mergeBase": "...", "skillDir": "...", "empty": false,
 "baseUnresolved": false, "lines": 0}
```

Then: no report — halt. `baseUnresolved` — halt ("no base branch resolved; the repo
has no origin/HEAD, origin/main, or origin/master — say which branch to diff
against"). `empty` — halt ("the captured diff is empty; every step commits, so the
implementation produced no change"). `lines` over 1500 — halt ("past the 1500 lines
the review will read; review by commit range instead").

## 3b. Review: the five lenses

Five read-only exploration agents, dispatched **in one message** so they run
concurrently, one per lens: `defects`, `spec-fidelity`, `conventions`, `domains`,
`compatibility`.

```
Read {skillDir}/agents/{lens}.md and act only as that reviewer. Read the
reference files it points you to, and no other file in that skill — its dispatch
and synthesis steps are not yours, and they describe git commands that would
write to a tree you are reviewing.

Wherever that file writes {skill_dir}, it means: {skillDir}

The diff, already captured so every reviewer reads the same one: {diffPath}
The acceptance criteria the change was measured against: {spec path}
The repository: {repo root}

Read the whole diff and whole files around it, not excerpts.

{for defects:} Your agent file states its own tool allowlist. It is tighter than
the one the other four reviewers get, and it governs — follow it as written.
{for the other four:} Read and report only — no command that writes, stages, or
checks anything out, and no fixing a finding instead of filing it.

Findings only. No summary, no verdict, nothing about how the run went. The one
exception is `ranWithNothingToCheck`: if what you were handed is missing or empty,
say so there. An empty findings list otherwise means you looked and found nothing,
and the two must not look alike.

End your reply with one fenced ```json block holding exactly these fields, and
nothing after it:
{"findings": [{"claim": "...", "locator": "...", "confidence": 0,
  "evidence": "...", "cost": "...", "fix": "..."}],
 "ranWithNothingToCheck": null}
```

Fill the `{skill_dir}` line with the literal text `{skill_dir}` on the left and the
real path on the right; it's the one brace that should reach the agent.

Then build the roster: for each lens, whether it `ran` (returned a parseable report),
whether it was `blocked` (its `ranWithNothingToCheck`), and its findings. A lens that
died is logged by name; the run goes on, and the summary says it went unchecked.

## 3c. Review: synthesize and fix

General agent.

```
[CONTEXT]

You are synthesizing a code review, then fixing what it found.

Follow the `multi-lens-review` skill's step 4 — synthesize — against the roster
below. Its dropping rules are the point: check every cited path against the
merge-base {mergeBase}, drop a finding whose evidence line is missing, move a
misfiled one rather than dropping it, and keep the collisions it tells you to keep.

The roster carries a `ran` flag per lens. A lens with `ran: false` died and checked
nothing; a lens with `blocked` set ran with nothing to check. Both are different
from a lens that looked and found nothing, and step 4 opens by telling you to say
so up front — a review missing a pass looks identical to one that passed it unless
you name the difference.

Then step 5, with one deviation: there is nobody here to ask which findings to
apply. Apply what you file under Defects and under Compatibility — those two cost
something the moment this ships, which is why step 4 sorts them first. Leave
Conventions, Domains and Fidelity for the human; those are judgment calls the
author gets to make. Apply one at a time and stop on any fix that turns out bigger
than its finding described. Say in `report` which you applied and which you left.

Each entry in `left` goes on the PR for whoever owns it. Write it as one short
plain-English sentence a non-programmer could follow: the decision, not the code.
No file paths, no finding numbers.

[STANDARDS]

Run the suite after and report `suiteGreen` honestly. [COMMIT] [AFTERWARD]

Roster:
{the roster, as JSON}

[REPORT]
{"report": "...", "applied": [], "left": [], "suiteGreen": true,
 "assumptions": [], "surprises": [], "unsure": []}
```

Then: no report — halt ("the synthesis agent returned nothing; five lenses ran and
their findings are lost").

## 4. Verify

General agent.

```
[CONTEXT]

Follow the `prove-it-works` skill: drive this project's real app against the
acceptance criteria in {spec path}. Passing tests are not the claim being checked
here — reach the behavior the way a user would, and show each criterion both
refusing the bad case and handling the good one where the criterion has one.

{if the suite is red:} The suite is currently RED. Find out whether that is yours
to fix or predates this branch, and say which in the report.
{if criteria were unbuilt:} These criteria were never built, so do not go looking
for them: {criteriaUnbuilt}

Fix what is broken. [STANDARDS] [COMMIT] Report `suiteGreen` after any fix.

Where a criterion shows up on a screen, screenshot it once it holds, if you have a
way to. Save the images under a `ship-screenshots` directory in the system temp
directory, never in the repo, and return their absolute paths in `screenshots`.
Nothing on a screen to show, or no way to capture one: leave it empty and say why
in the report.

If the app cannot be started from the repo's documented setup, say that plainly
and set `ran` false. A verification that never ran and a verification that passed
look identical in a summary unless you name the difference. [AFTERWARD]

[REPORT]
{"ran": true, "report": "...", "criteriaConfirmed": [], "fixed": [],
 "screenshots": [], "suiteGreen": true,
 "assumptions": [], "surprises": [], "unsure": []}
```

Then: no report, or `ran` false — log that the criteria are unconfirmed outside the
suite, and go on. Verify never halts the run.

## 5a. Open

General agent.

```
[CONTEXT]

Open a draft pull request for this branch by following {ship-spec dir}/references/open.md.
The SPEC this branch builds is {spec path}.

Review findings left for the author, to raise as open questions on the lines they
concern: {left, or "none"}.

[ARTIFACTS] They are not uncommitted work that should stop you, and not a risk to
report. Anything else uncommitted still stops you.

Return what you sent in `title`, `body` and `notes` whether or not the PR opened,
and the base branch you used. [AFTERWARD]

[REPORT]
{"prUrl": "...", "notOpenedReason": "...", "base": "...", "title": "...",
 "body": "...", "notes": [{"path": "...", "line": 0, "body": "..."}],
 "assumptions": [], "surprises": [], "unsure": []}
```

Then: no report — halt ("the PR agent returned nothing; the work is committed, maybe
pushed, but no PR was described").

## 5b. Open: check the description

General agent, fresh, so the session that wrote the description isn't the one that
checks it.

```
[CONTEXT]

Someone who never saw this code written described it for a reviewer. Check that
description against the code. Run `git diff {base}...HEAD` and read it yourself;
the SPEC is {spec path}.

Look for: a claim the diff does not back, a why with no source (a commit or the
SPEC), a risk it missed, a note that would still be true with the diff hidden, and
anything in the body or a note's plain paragraph a non-technical reader would trip
on. Skip wording. An analogy or drawing that is wrong gets fixed, not cut.

Keep the line naming the model at the end of the body and of each note. A note you
add or rewrite ends with your own model's name and ID, taken from your system
prompt or harness, and keeps the shape the others have: the technical sentences,
then a plain paragraph for a non-technical reader.

{if a PR opened:} Fix each one on {prUrl} itself: the body with `gh pr edit
--body-file`, a wrong note by editing that review comment, a missed risk as a new
comment on its line. One pass, no second round.
{if not:} The PR was not opened, so return the corrected `title`, `body` and
`notes`.

List each change in `changed`, one line each.

{title, body, and notes from 5a, as JSON}

[REPORT]
{"changed": [], "title": "...", "body": "...", "notes": []}
```

Then: no report — the description went out unchecked; say so in "Needs you". If the
PR opened, the PR is the only true copy of the description. If it didn't, use the
checked title, body, and notes in the summary.
