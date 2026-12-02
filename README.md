# agent-skills

Portable agent skills + coding standards, packaged for OpenCode, Crush, and
Claude Code (all use the standard `SKILL.md` agent-skills format).

## Contents

| Path | What it is |
|---|---|
| `skills/sandi-metz-design/` | OO design the Sandi Metz way (POODR, 99 Bottles, the Metz Rules) |
| `skills/idiomatic-ruby-and-rails/` | Ruby/Rails conventions and idioms |
| `skills/clean-code-and-refactoring/` | Changeability heuristics and a code-smells catalog |
| `skills/prove-it-works/` | Failure-first, end-to-end proof that a change actually works |
| `skills/refactor/` | `/refactor`: behavior-preserving cleanup pass over the last commit (subtract, then readability), tests green before and after; its checklists live in `clean-code-and-refactoring` |
| `skills/tdd/` | Disciplined red-green-refactor loop with an observed-failure gate (ported from Test Double's MIT-licensed [han](https://github.com/testdouble/han) plugin — see `skills/tdd/LICENSE`) |
| `skills/frontend-design/` | Distinctive, non-templated visual design for new or reshaped UI (vendored verbatim from Anthropic's Apache-2.0 [frontend-design](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design) Claude Code plugin at `44490cc` — see `skills/frontend-design/LICENSE.txt`) |
| `skills/slice/` | Cut an idea down to one vertical slice and write it as a SPEC (job story + Given/When/Then criteria) in `docs/specs/` |
| `skills/preparatory-refactor/` | Before a feature: the 0–3 behavior-preserving refactors that would shrink its diff. Identifies, never edits |
| `skills/multi-lens-review/` | Five parallel read-only reviewers (defects, SPEC fidelity, conventions, domains, compatibility), 80+ confidence findings with evidence |
| `skills/commit/` | Atomic commits whose messages record the why, risks, tradeoffs, and what wasn't checked |
| `skills/ship-spec/` | Runs a SPEC through prepare → `tdd` → review → verify → draft PR, each step in a fresh subagent |
| `skills/diff-explainer/` | A self-contained HTML walkthrough of a change's why, risks, and tradeoffs, written to a local file |
| `skills/ask-agent/` | How best to ask the agent for something — prompt, `AGENTS.md`, skill, command, subagent, formatter/hook/plugin — checked against OpenCode's or Claude Code's current docs |
| `skills/understand/` | Learn a change or feature Socratically: questions about consequences, grounded in the real code |
| `skills/eli5/` | Explain something unfamiliar plainly: one analogy, real values, a drawing |
| `skills/rubber-duck/` | Think out loud; facts get settled by read-only checker subagents, judgments stay yours |
| `skills/domain-model/` | Turn a described business process into language, events, rules, aggregates, and contexts in `docs/domains/` |
| `AGENTS.md` | Global coding standards (TDD-first, testing rules, definition of done) |
| `install.sh` | Symlinks everything into place for OpenCode and Crush |
| `install-claude.sh` | Symlinks everything into place for Claude Code, minus the skills its plugins already provide |

The eleven skills from `slice` down are ported from thoughtbot's MIT-licensed
[the-process](https://github.com/thoughtbot/the-process) at `b07b35e` (each has
its own `LICENSE`), with the Claude Code-specific parts rewritten so they run in
any harness with skills and subagents. `ask-agent`, `ship-spec`, and
`diff-explainer` are our own versions of upstream's `ask-claude`, `ship`, and
`diff-explainer`, which depend on Claude Code's docs, Workflow tool, and
Artifact tool. `ship-spec` is renamed so it doesn't collide with Claude Code's
built-in `/ship`.

## Building a feature

The skills chain, each step ideally in a fresh session:

1. `domain-model` (optional) when the business process itself is unclear.
2. `slice` to cut the idea to one SPEC. `understand`, `eli5`, or `rubber-duck`
   to check you follow it.
3. `preparatory-refactor`, then `tdd` against the SPEC, then
   `multi-lens-review` and `prove-it-works`. Or hand steps 3 onward to `ship-spec`,
   which runs them unattended and opens a draft PR.
4. `diff-explainer` to see why the change looks the way it does before you put
   your name on it.

## Install (work machine)

```sh
gh repo clone leopolicastro/agent-skills ~/Projects/agent-skills
~/Projects/agent-skills/install.sh
```

The script symlinks:

- each `skills/<name>` → `~/.agents/skills/<name>` (discovered by both
  OpenCode and Crush)
- `AGENTS.md` → `~/.config/opencode/AGENTS.md` (OpenCode's global
  instructions), only if you don't already have one; an existing file is never
  overwritten, so merge by hand instead.

Then check the skills list in OpenCode or Crush to confirm all eighteen skills
are listed (`refactor` is user-invoked only, so it may not appear in the
model's list).

## Install (Claude Code)

```sh
./install-claude.sh
```

The script symlinks:

- each `skills/<name>` → `~/.claude/skills/<name>`, except the skills in its
  `SKIP_SKILLS` list, `tdd` and `frontend-design`. It expects those from the
  `han-coding` and `frontend-design` plugins, and removes any link to them an
  earlier run left behind. Without those plugins, take them off the list.
- `AGENTS.md` → `~/.claude/CLAUDE.md`, only if you don't already have one; an
  existing file is never overwritten, so merge by hand instead.

Then run `/skills` in Claude Code to confirm all sixteen skills are listed
(`refactor` is user-invoked only, so it may not appear in the model's list).

## Updating

Because everything is symlinked, updates to existing skills are just:

```sh
git pull
```

A pull alone doesn't install a skill it adds. When one does, re-run
`./install.sh`, and `./install-claude.sh` for Claude Code (both are
idempotent).

Neither script removes links, so when a pull deletes or renames a skill,
remove its now-broken link by hand:

```sh
rm ~/.agents/skills/<name>    # OpenCode and Crush
rm ~/.claude/skills/<name>    # Claude Code
```

`skills/frontend-design/` is a vendored copy, so `git pull` won't pick up
upstream changes. To refresh it, copy `SKILL.md` and `LICENSE.txt` from the
upstream plugin's `skills/frontend-design/` and update the commit in the table
above.

The the-process ports don't track upstream either. To pull in later changes,
diff upstream's `skills/` against `b07b35e` and carry the changes over by hand,
keeping the agent-agnostic rewrites.

## Using with Crush

Crush discovers `~/.agents/skills` by default. Its global instructions and
other config live in
[crush-config](https://github.com/leopolicastro/crush-config).
