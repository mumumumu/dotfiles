---
name: pull-request
description: Open a pull request for the current branch with a short, scannable, slop-free description. Reads the branch's commits and diff, writes a ticket-number-free title and body, and creates the PR with gh. Use for "open a PR", "put this up for review", "/pull-request", or updating an existing PR's description.
---

# pull-request — open a PR worth reading

The description is the deliverable. Anyone can run `gh pr create`; the job here is a body a
reviewer reads once, understands, and doesn't have to reconstruct from the diff.

## Before writing

1. **Check the branch.** Not `main`. Nothing uncommitted that belongs in the PR. Pushed
   (`git push -u origin HEAD` if not).
2. **Read the work**, not just the commit subjects: `git log main..HEAD` and
   `git diff main...HEAD`. The body describes the branch's net effect, which is often not what the
   individual commit messages say.
3. **Check for an existing PR** (`gh pr view --json url,body`). If one exists, update its
   description instead of erroring — same writing rules.
4. **Pick the base.** `main` normally. If the branch was cut from another open branch, target that
   branch and say so in one line at the top.

## No ticket numbers, anywhere

Not in the title, not in the body. The branch name carries the Linear id (`jeff/m-1122-...`) and
that's what links the PR to the ticket — repeating it just adds a token a reader has to go look up.

This holds for *other* tickets too. Follow-up work, a related bug, work deliberately deferred: say
what the work is, not which ticket tracks it.

- Yes: `Follow-up to the fix that stopped the document job from crashing on push.`
- No: `Follow-up for M-1127.`

## Title

Descriptive, imperative. Say what the branch does, not which area it touches.

- Yes: `Backfill insurer template documents that were never generated`
- No: `M-1122: fix documents`, `Various improvements to document generation`

## Body

Aim for under 200 words. This shape works; deviate when the change calls for it:

```
**Before:** what was broken or missing, concretely. Name the symptom someone actually saw.

**After:** what's true now, in a sentence. Add a usage line or command in a fenced block if the
change adds one.

**How:**

- The decision a reviewer would otherwise have to reverse-engineer, and why it went that way.
- A deliberate non-obvious choice, with the reason it isn't the other thing.
- Scope boundaries — what's intentionally excluded and why.

One line on verification beyond the unit tests, if there was any.
```

End the body with:

```
🤖 Generated with [Claude Code](https://claude.com/claude-code)
```

Create it with a heredoc so the formatting survives:

```bash
gh pr create --base main --title "..." --body "$(cat <<'BODY'
...
BODY
)"
```

## What makes a PR body slop

Cut all of it:

- **Ceremony sections.** `## Summary`, `## Changes`, `## Test Plan`, `## Type of change`,
  checklists, emoji headers. Add a section when there's something to put in it, never as a template.
- **Narrating the diff.** "Modified `foo.py` to add a helper, updated `bar.py` to call it." The
  reviewer has the diff. Tell them the part the diff can't: why.
- **Bullets without a why.** "Added `TEMPLATE_IDS` to the subtask classes" is a diff line. "…so a
  caller can ask any subtask which documents it needs, without `mighty.tasks` depending on document
  generation" is a reason.
- **Inventory of tests.** "Added 7 tests covering X, Y, Z." The test files are in the diff. A
  verification line is worth writing only for something the tests don't show — a real run, a
  staging check, a manual repro.
- **Preamble.** "This PR introduces…", "In this change we…". Start with the fact.
- **Padding adjectives.** comprehensive, robust, seamless, powerful, significantly. If the change
  is significant, the description shows it.
- **Restating the ticket.** The branch links it; don't paste the acceptance criteria back, and
  don't cite the id (see above).

## Truthfulness

- Claim only verification you actually ran. No "tested locally" for something you didn't run, and
  no test counts you didn't read off a real run.
- Known gaps, follow-ups, and things left broken go in the body. A reviewer finding them
  unannounced is worse than reading about them.
- Don't reference superseded or abandoned PR numbers — describe the behavior directly. Same
  reasoning as ticket ids: a number the reader has to resolve elsewhere isn't information.

## After creating

Report the URL and the title. Nothing else — no summary of what you just wrote.
