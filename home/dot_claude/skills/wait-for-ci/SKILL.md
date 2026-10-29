---
name: wait-for-ci
description: Wait for CI to finish on the current branch's PR, then triage the results and PR comments into feedback worth acting on. Use for "wait for CI", "check if CI passed", "did the build go green", "check the PR comments", or after pushing when you want the verdict.
---

# wait-for-ci — wait, then triage

Block until every check on the current branch's PR settles, then turn the results and the PR's
comments into a short list of things actually worth fixing.

Two halves, and the second is the one with judgment in it. A green check does not mean there's no
feedback, and a bot finding does not mean there's a defect.

## 1. Confirm you're waiting on the right commit

The most common way this goes wrong: reading a *previous* commit's results and reporting them as
the new ones.

```bash
git rev-parse HEAD
gh pr view --json number,headRefOid,url
```

- `headRefOid` != local HEAD → the branch has unpushed commits. Push, or stop and say so.
- Right after a push, checks for the new SHA may not be registered yet, and `gh pr checks` will
  happily report the last run as complete. Confirm checks exist for the current SHA before
  watching:

```bash
gh api repos/{owner}/{repo}/commits/$(git rev-parse HEAD)/check-runs --jq '.check_runs[].name'
```

## 2. Wait

```bash
gh pr checks --watch --interval 30
```

Run it with Bash `run_in_background` — CI takes minutes, and a background command that exits on its
own gives you one notification when it's done. Don't poll in a loop, and don't use `--fail-fast`:
you want every check's verdict, not just the first failure.

Exit codes: `0` all passed, `8` still pending, anything else means a failure. `--json bucket,name,state,link`
gives the same thing parseable, bucketed as `pass` / `fail` / `pending` / `skipping` / `cancel`.

Statuses worth knowing:

- **cancelled** is not a failure. Review workflows often set `cancel-in-progress`, so pushing again
  kills the in-flight run. A cancelled check means re-check, not re-fix.
- **A check that only runs the reviewer bot passes as long as the bot ran.** Its findings live in a
  PR comment. Green there tells you nothing about whether the review was clean — go read it.

## 3. Read every feedback surface

`gh pr view` does not show inline review comments. All three:

```bash
gh pr view --json comments  --jq '.comments[] | {author: .author.login, createdAt, body}'
gh pr view --json reviews   --jq '.reviews[]  | {author: .author.login, state, body}'
gh api repos/{owner}/{repo}/pulls/{number}/comments \
  --jq '.[] | {author: .user.login, path, line, body}'
```

- Ticket-linkback comments from integration bots are noise. Skip them.
- For an automated reviewer that re-runs per push, **only the newest comment counts** — earlier ones
  describe code you've already changed. For humans, every unaddressed comment counts regardless of age.

## 4. Triage a failure

Get the actual log before theorising. GitHub Actions: `gh run view <run-id> --log-failed`.
External checks (Buildkite and friends): follow the `link` from `gh pr checks`.

Then place it in one of three buckets, because the response differs:

- **Your bug** — the diff broke it. Fix it.
- **Pre-existing** — already broken on `main`. Check before assuming otherwise; it's not this
  branch's job, and say so rather than quietly fixing it. If `main` has since fixed it, rebase
  onto `main` (`git fetch && git rebase origin/main`, then `git push --force-with-lease`) instead
  of carrying the fix in the PR. Never merge `main` into the branch.
- **Flake** — infra, timeout, network, a known-flaky test. Re-run once. If it fails the same way
  twice it isn't a flake.

## 5. Decide what's addressable

Verify each finding against the code before acting on it. Automated reviewers state wrong things
confidently, and severity or confidence markers in their output are a starting point, not a verdict.

**Addressable:** a reproducible failure; a finding that points at a real defect you can confirm in
the code; a reviewer asking for a change you agree with; a stale PR description that no longer
matches the diff.

**Not addressable:** a finding built on a misreading of the code; a suggestion that contradicts the
codebase's existing conventions; scope creep dressed as a review note; style the formatter already
owns; a request to add tests for behavior already covered.

Dismissing a finding is a real outcome. Say which ones you dismissed and why — silently dropping one
looks identical to missing it.

## 6. Report

A few sentences:

- What passed, what failed, what's still pending.
- Each addressable item, with what you'd do about it.
- What you dismissed, one clause each.

Then stop. Fix things only if the invocation asked you to, or after the user says go — waiting for
CI is a question, and the answer is the deliverable.
