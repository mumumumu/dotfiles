---
name: atomic-commits
description: Break down code changes into logical, atomic commits with clear messages following best practices for reviewability and maintainability
---

# Atomic Commit Craftsmanship

## Core Philosophy

Every commit should:

- Represent ONE logical change that could be reverted independently
- Pass all tests (the codebase should work at every commit)
- Have a clear, descriptive message explaining WHY, not just what
- Be reviewable in isolation (5-10 minutes max to review)

## Commit Message Format

Use Conventional Commits format:

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types:**

- `feat`: New feature
- `fix`: Bug fix
- `refactor`: Code change that neither fixes a bug nor adds a feature
- `perf`: Performance improvement
- `test`: Adding or updating tests
- `docs`: Documentation only
- `style`: Code style changes (formatting, semicolons, etc.)
- `chore`: Build process, dependencies, tooling
- `revert`: Reverting a previous commit

**Subject line rules:**

- Imperative mood ("add" not "added" or "adds")
- No period at the end
- 50 characters or less
- Lowercase after type prefix

**Body (optional but encouraged):**

- Wrap at 72 characters
- Explain WHAT and WHY, not HOW
- Reference issues/tickets

## Commit Breakdown Strategy

### 1. Analyze the Working Directory First

Before making commits, run:

```bash
git status
git diff
git diff --stat
```

Identify distinct categories of changes:

- Dependency updates
- Configuration changes
- Refactoring/code cleanup
- New functionality
- Tests for new functionality
- Documentation updates
- Bug fixes

### 2. Use Interactive Staging

Stage changes incrementally:

```bash
git add -p <file>    # Stage hunks interactively
git reset -p <file>  # Unstage hunks interactively
```

### 3. Commit Order (Follow This Sequence)

**Bottom-up dependency order:**

1. **Infrastructure/dependencies first**

```
   chore(deps): upgrade django from 4.2 to 5.0
```

2. **Configuration changes**

```
   chore(config): add CORS settings for new frontend domain
```

3. **Refactoring/preparation**

```
   refactor(users): extract email validation to separate function

   This will be reused in the new registration flow
```

4. **Core implementation**

```
   feat(auth): add OAuth2 authentication flow

   - Implement token exchange
   - Add refresh token handling
   - Store tokens securely in httpOnly cookies

   Closes #123
```

5. **Tests for the implementation**

```
   test(auth): add OAuth2 flow test coverage

   - Test successful authentication
   - Test token refresh
   - Test error handling for invalid tokens
```

6. **Documentation**

```
   docs(auth): document OAuth2 setup and configuration
```

### 4. Common Patterns

**Feature with multiple parts:**

```bash
# Bad: One giant commit
feat(payments): add stripe integration with refunds and webhooks

# Good: Logical progression
feat(payments): add Stripe API client configuration
feat(payments): implement payment intent creation
feat(payments): add webhook handler for payment events
feat(payments): implement refund functionality
test(payments): add test coverage for payment flows
```

**Refactoring + Feature:**

```bash
# Separate the refactor from the feature
refactor(models): extract User.full_name to property

This prepares for adding middle name support

---

feat(users): add middle_name field to User model

Updates full_name property to include middle name
```

**Bug fix with test:**

```bash
# Test first to demonstrate the bug
test(api): add failing test for pagination edge case

Demonstrates issue #456 where last page returns incorrect results

---

fix(api): handle pagination correctly when total is multiple of page_size

The pagination logic was off-by-one when the total number
of items was exactly divisible by the page size.

Fixes #456
```

### 5. Interactive Rebase for Cleanup

After making commits, clean them up:

```bash
git rebase -i HEAD~5  # Edit last 5 commits
```

Common operations:

- `reword`: Change commit message
- `squash`: Combine with previous commit
- `fixup`: Like squash but discard this commit's message
- `edit`: Pause to amend the commit
- `drop`: Remove the commit entirely

### 6. Commit Size Guidelines

**Too small:**

- Single-line changes that aren't meaningful alone
- Fixing a typo across multiple commits
- Partial implementation that breaks tests

**Too large:**

- Multiple features in one commit
- Refactoring + new feature together
- Changes to unrelated parts of the codebase
- More than ~300 lines changed (unless auto-generated)

**Just right:**

- A complete logical unit
- All tests pass
- Could be cherry-picked to another branch if needed
- Takes 5-10 minutes to review

### 7. Real-World Examples

**Example: Adding a New API Endpoint**

```bash
# Commit 1: Data layer
feat(models): add Transaction model for payment records

# Commit 2: Serialization
feat(api): add Transaction serializer with validation

# Commit 3: View logic
feat(api): add transaction list and detail endpoints

# Commit 4: URL routing
feat(api): register transaction endpoints in URL config

# Commit 5: Tests
test(api): add comprehensive transaction endpoint tests

# Commit 6: Documentation
docs(api): document transaction API endpoints in OpenAPI schema
```

**Example: Refactoring**

```bash
# Commit 1: Extract without changing behavior
refactor(auth): extract token generation to separate module

No functional changes, pure code organization

# Commit 2: Add new functionality
feat(auth): add token expiration configuration

Allows per-user token expiration settings

# Commit 3: Update tests
test(auth): update tests for configurable token expiration
```

### 8. Red Flags (When NOT to Commit)

- Tests are failing
- Code has debug statements or console.logs
- Linter errors exist
- Merge conflict markers present
- Unrelated changes are included
- Commit message is vague ("fix stuff", "wip", "updates")

### 9. Django/Python Specific Patterns

**Migrations:**

```bash
# Always separate migration from the model changes if complex
feat(users): add profile picture field to User model

python manage.py makemigrations

# In separate commit:
chore(migrations): add migration for User.profile_picture
```

**Dependencies:**

```bash
# Requirements changes separate from usage
chore(deps): add pillow for image processing

# Then:
feat(users): add profile picture upload with thumbnail generation
```

### 10. React/TypeScript Specific Patterns

**Type changes:**

```bash
# Types first
refactor(types): update User interface to include profilePicture

# Then implementation
feat(profile): add profile picture upload component
```

**Component splits:**

```bash
# Extract component first
refactor(profile): extract AvatarUpload from ProfileForm

# Then add features
feat(profile): add drag-and-drop to avatar upload
```

## When Working with Claude Code

When Claude Code makes changes, explicitly ask it to:

1. **"Break these changes into atomic commits with conventional commit messages"**
2. **"Show me the git commands to stage and commit these changes logically"**
3. **"Review these commits - are they too big? Too small?"**

Ask Claude to explain the commit sequence and why each commit is separate.

## Anti-Patterns to Avoid

- "WIP" commits on main branch
- "Fix", "Update", "Change" without context
- Mixing whitespace changes with logic changes
- Commits that break the build
- Commits with TODOs or commented-out code
- Generic messages like "address PR feedback"

## Quick Reference Commands

```bash
# Stage specific lines
git add -p

# Commit part of a file
git add -p file.py
git commit -m "feat(users): add email validation"
git add file.py  # Stage remaining changes
git commit -m "feat(users): add password strength check"

# Amend last commit (before pushing)
git commit --amend

# Split last commit
git reset HEAD~1
git add -p
git commit -m "first part"
git add -p
git commit -m "second part"

# Review your commits before pushing
git log --oneline -10
git log -p -3  # Show diffs for last 3 commits
```

## Success Metrics

Good commits lead to:

- Easier code review (reviewer can understand each change)
- Easier debugging (git bisect works well)
- Easier reverts (can remove one feature without affecting others)
- Better history (git log tells a story)
- Cleaner cherry-picks (can port specific features to other branches)
- Do not co-author any commits or mention Claude at all
