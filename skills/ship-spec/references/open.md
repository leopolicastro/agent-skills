# Opening the draft PR

> Adapted from the autonomous mode of the `pr` skill in thoughtbot's MIT-licensed
> the-process — see this skill's [LICENSE](../LICENSE).

Nobody is there: a human finds the draft PR later, rewrites the description, and
marks it ready. You write the description, since nobody else will. Its job is the
why, not the what — the diff already shows what. Short beats thorough; a reviewer
skims a long PR.

## Recon

Base branch: the repo default (`gh repo view --json defaultBranchRef`, falling back to
`main`).

Read, don't ask:

- `git status`. Uncommitted changes, apart from the run's own artifacts, or sitting on
  the base branch: stop, and make the reply say why.
- `git log <base>..HEAD` and `git diff <base>...HEAD --stat`.
- House style: `gh pr list --state merged --limit 15 --json title,body`, plus
  `git log <base> --oneline -20` for repos without `gh` history. Look at mood ("Add"
  vs "Added"), prefixes (`feat:`, `[JIRA-123]`), capitalization, how code names are
  marked, length, and where bodies put issue links.
- PR template: `pull_request_template.md`, any case, in `.github/`, the repo root, or
  `docs/`. A `.github/PULL_REQUEST_TEMPLATE/` folder holds several; pick the one that
  fits the branch.
- The issue the branch works on: a number or issue URL in the branch name, the
  commits, or the SPEC. Only what those say; don't search the tracker for a match.

If `gh` isn't available, say which checks you skipped and carry on with git.

## Gather the why

Commit bodies first, then the SPEC, then the diff. A reason none of them state is
"not recorded", never a guess. A plausible why that's wrong is worse than none,
because the reviewer approves on it.

## The title

Imperative, under about 65 characters, in the house style, since GitHub appends
` (#123)` and it becomes a squash commit's subject. Name the observable change, not
the mechanism.

## The body: plain English

Write it for someone who uses the product but never reads the code, like the support
lead. What changed for the people using it, and why. No file paths, commit SHAs, code
names, or jargon; those belong in the notes. Wrap at 72.

- Bad: "Adds a PDF format to `InvoicesController#show` (a3e96d0)."
- Good: "Support resends old invoices by hand a few times a week. Now customers can
  download them as PDFs."

Open with what prompted the change ("Now that …", "Prior to this, …", or the problem
in one sentence), then what changed, a sentence or two. Caveats get their own short
paragraph ("For the time being, …"). Short paragraphs, no headings or bold. Links at
the bottom, reference-style.

**House style sets the shape.** A PR template replaces the default body: keep its
headings in order, fill each under these rules, and delete its instruction comments
(`<!-- -->`). Tick a box only when the branch backs it. A section nothing on the
branch speaks to gets "Not recorded." No template: lay it out like recent merged PRs.
Neither: use the default below.

**Link the issue** recon found, on its own line: `Closes #42` (`owner/repo#42` for
another repo), where the template or recent PRs put it, else last before the
attribution line. `Refs #42` instead when the commits or SPEC say the branch does
only part of it. None found: no line.

**Screenshots only when you were handed URLs.** Local screenshot paths can't be
embedded, so leave them out of the body; the run reports them to the user.

The default body:

```markdown
{what changed for the people using it, and why, one to three sentences}

{Closes #N. Leave out when recon found no issue.}

{the attribution line}
```

## The notes: on the lines

Each risk, tradeoff, or open question becomes an inline review comment on the line
it's about, starting `**Risk:**`, `**Tradeoff:**`, or `**Open question:**`. Most
branches get two to four; a typo fix gets none. Review findings the run left for the
author become open questions.

Each note is two sentences at most, for the engineer: what we do and why, with
"since" or "because", then a suggestion rather than an order ("We might want …"). An
open question ends on its question. When a case makes the question, ask with the case:
"What happens if we pass an empty cart?", then the call that shows it, with real
values, in a code block.

Then say each note plainly, in a short paragraph under it for someone who's never read
code, the way the `eli5` skill explains: what happens to a person, then one everyday
analogy. No code names or programmer words like job or callback. When order or flow is
the point, add a small drawing in a code block, under 60 characters wide, since
GitHub's comment column is narrow. Real values from the branch only; no drawing beats
an invented one.

````markdown
**Risk:** We charge the card before saving the `Payment`, so a failed
save leaves a charge with no record. We might want to save it first.

The customer pays, but their invoice still says unpaid, and support
has nothing to look up. It's a cashier who runs your card and then
drops the receipt in the bin.

```
card charged $40 --> saving the payment fails
                          |
                          v
     invoice still "unpaid", no payment on file
```

_Claude Opus 5.5 (claude-opus-5-5)_
````

## Voice

"We" for the team, at least once in the body and in each note; never "I".
Conversational: contractions, easy words, short sentences. No sales words, and no
stiff ones like "Consider", "Ensure", or "potential issue". A risk stays plain: no
jokes about lost data. Numerals ("3 retries"), unless the number starts a sentence.
No emoji. Every claim still comes from the branch.

## Attribution

Name the model you're running, from your system prompt or harness: its name and exact
ID, like `Claude Opus 5.5 (claude-opus-5-5)`. Don't know it? Write `an AI model`.
Never guess a model.

- **Body**, last line, its own paragraph: `_Written by {model} ({ID}) with ship-spec. No
  human has edited this yet._`
- **Each note**, its own last line: `_{model} ({ID})_`. Notes show up one at a time
  on GitHub, so each needs it.

That's the only attribution. No "Generated with" line or co-author trailer on top of
it.

## Open it

Push (`git push -u origin HEAD`), whatever the host. Then, on GitHub with `gh`, write
the body to a temp file so backticks and newlines survive the shell:

```bash
gh pr create --draft --base <base> --title "<title>" --body-file <tmpfile>
```

Post the notes as one review, so the PR gets one notification, not ten:

```bash
gh api repos/{owner}/{repo}/pulls/<n>/reviews --input review.json
# {"event": "COMMENT", "commit_id": "<head sha>", "comments": [
#   {"path": "app/models/order.rb", "line": 4, "side": "RIGHT",
#    "body": "**Risk:** ...\n\n{plain paragraph}\n\n_{model} ({ID})_"}]}
```

`line` has to be a line in the diff, numbered in the new file. Post no other comment.

Not GitHub, no `gh`, or a call fails: don't look for a workaround. Return the title,
body, and notes; the run hands them to the user ready to paste.
