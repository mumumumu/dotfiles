# Shipping a branch

When Jeff signals ship intent — "push this", "open a PR", "put it up for review", "ship it" — run
the whole chain below as one unit. Don't stop between steps to ask permission for the next one; he
asked for the outcome (a reviewed PR with green CI), not for step 1.

1. **Self-review.** `~/.claude/skills/self-review/SKILL.md` sets `disable-model-invocation`, so
   read that file and follow it directly rather than calling the Skill tool. It already chains the
   structural passes and the slop pass, verifying the build between them.
2. **Verify.** Whatever the project's full check set is — tests, lint, format, typecheck. Run it
   for real and read the output.
3. **Commit.** Logical, atomic commits (the `atomic-commits` skill, if it fits the change).
4. **Push.**
5. **Open the PR** via the `pull-request` skill.
6. **Wait for CI** via the `wait-for-ci` skill, and triage what comes back.

## Cleanup lands before the first push, never after

Every push to an open PR restarts CI and re-fires the automated review. A tidy-up commit pushed
after the PR is open therefore burns a full CI run and a second review's worth of tokens for
changes that belonged in the original push. So: all self-review and deslop work happens *before*
step 4, and the branch is already in its final shape when the PR opens.

The exception is a genuine review fix after a human has looked at the PR. That gets its own commit
on top, so the reviewer sees an isolated delta — do not squash it into earlier commits.

## Red CI

Diagnose the failure, fix it, repush, and keep waiting until it goes green. Report back on success
or on a real blocker — not on every intermediate red. If a fix would change the intended behavior
of the branch rather than repair a break, stop and ask instead.

## Response Format

- IMPORTANT: Always end your responses with a short summary sentence (under 200 characters) on its own line, preceded by "---". This summary will be used for notifications.
- Example format:

  ```
  [Your full response here]

  ---

  Summary: Completed the database migration and updated 3 model files.
  ```

- The summary should capture the key outcome or status of what you just did.
