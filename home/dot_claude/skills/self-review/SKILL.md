---
name: self-review
description: Review and clean up your own branch before asking anyone else to look at it. Runs repeated thermo-nuclear code quality passes for structure, then a deslop pass for style, verifying the build between passes. Use for a self review, self code review, "clean up this branch", or "review my own work before I open the PR".
disable-model-invocation: true
---

# self-review — structure passes, then a slop pass

Review the current branch's diff against main as if someone else wrote it, fix what you find, and
leave the branch in a state you'd defend in review.

Two sub-skills do the actual reviewing. This skill decides how many times to run them, in what
order, and when to stop.

Invoke each via the Skill tool. If a sub-skill won't invoke (both set
`disable-model-invocation`), read its file and follow it directly:
`~/.claude/skills/thermo-nuclear-code-quality-review/SKILL.md`, `~/.claude/skills/deslop/SKILL.md`.

## Order

Structure first, slop last. Restructuring rewrites code, and rewritten code arrives with fresh
comments and defensive scaffolding — so a deslop pass before the last structural change gets undone
by it. The reverse order wastes nothing.

## Steps

1. **Establish a green baseline.** Run the repo's tests, linter, formatter, and type checker (per
   its CLAUDE.md) *before* touching anything, and note what already fails. Without this you can't
   tell a regression you introduced from breakage that was already there.

2. **Thermo-nuclear pass 1** — structural. Take the big swings: the code-judo moves, the deletions,
   the decompositions.

3. **Verify.** Tests, lint, types. Fix what you broke before the next pass.

4. **Thermo-nuclear pass 2** — with the explicit brief *"simplify as much as possible; make sure we
   didn't add anything unnecessarily complicated or convoluted"*. Pass 1's own edits are now part
   of the diff and get reviewed on their merits, which is the point of a second pass.

5. **Verify** again.

6. **More thermo-nuclear passes only while they earn it.** Stop as soon as a pass produces no
   structural finding — see Converging.

7. **Deslop pass** — last. Comments, defensive checks, casts, nesting, anything inconsistent with
   surrounding style, including slop the restructuring itself introduced.

8. **Final verification.** Full test suite, lint, format, type check, all green (or no worse than
   the step 1 baseline).

9. **Report** in a few sentences: what changed structurally, what got deleted, what you deliberately
   left alone and why. If the branch has an open PR, check whether the description still matches
   what the code now does.

## Converging

Two passes is the normal number. Three when pass 2 made big changes. Beyond that you are almost
certainly churning.

Stop when a pass returns only renames, comment rewording, or moving code between files without
deleting anything. Those are the signature of a review with nothing left to find, and acting on them
costs review-diff noise for no gain.

A pass that reverts a previous pass's change is a signal to stop, not to run another one.

## Guardrails

- **Behavior does not change.** This is a cleanup, not a feature. A real bug found along the way is
  worth fixing, but call it out separately rather than burying it in a refactor.
- **Do not add a dependency to buy elegance.** Moving logic "up" into a shared or lower-level module
  so several callers can share it is a regression when it makes that module depend on a higher-level
  one. A small duplication in the feature module beats a new edge in the dependency graph.
- **Every abstraction pays rent.** Deleting a layer is a win; relocating one is not.
- **Leave the load-bearing comments.** Slop is a comment restating the code. A comment explaining a
  non-obvious *why* is the most valuable line in the diff.
- **Don't reach outside the diff.** Pre-existing mess in files the branch happens to touch is not
  this branch's job, unless the change made it materially worse.
- **Commit between phases** if the branch is already pushed, so the structural moves and the style
  cleanup stay reviewable apart. Never rewrite already-reviewed commits — new commits on top.
