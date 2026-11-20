# agent-skills

Portable agent skills + coding standards, packaged for OpenCode and Crush
(both use the standard `SKILL.md` agent-skills format).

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
| `AGENTS.md` | Global coding standards (TDD-first, testing rules, definition of done) |
| `install.sh` | Symlinks everything into place for OpenCode and Crush |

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

Then check the skills list in OpenCode or Crush to confirm all seven skills
are listed.

## Updating

Because everything is symlinked, updates are just:

```sh
git pull
```

Re-run `./install.sh` only if new skills were added (it's idempotent).

`install.sh` never removes links, so when a pull deletes a skill, remove its
now-broken link by hand:

```sh
rm ~/.agents/skills/<name>
```

`skills/frontend-design/` is a vendored copy, so `git pull` won't pick up
upstream changes. To refresh it, copy `SKILL.md` and `LICENSE.txt` from the
upstream plugin's `skills/frontend-design/` and update the commit in the table
above.

## Using with Crush

Crush discovers `~/.agents/skills` by default. Its global instructions and
other config live in
[crush-config](https://github.com/leopolicastro/crush-config).
