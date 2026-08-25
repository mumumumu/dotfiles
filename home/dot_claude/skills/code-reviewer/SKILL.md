---
name: code-reviewer
description: This skill should be used when the user requests a code review before merging changes. Performs comprehensive pre-merge code reviews by analyzing git diffs between the current branch and the base branch (typically main). Reviews code quality, security vulnerabilities, performance issues, and architecture/design patterns. Use when the user asks to "review my code", "review this PR", "check my changes", or similar requests before merging to main.
---

# Code Reviewer

## Overview

Perform comprehensive pre-merge code reviews by analyzing changes between the current branch and a base branch. Check for code quality issues, security vulnerabilities, performance problems, adherence to best practices, and architectural concerns. Provide structured, actionable feedback with severity levels to help improve code before human review.

## When to Use This Skill

Invoke this skill when the user requests:
- "Review my code"
- "Review this PR/pull request"
- "Check my changes before I merge"
- "Give me a code review"
- "What should I fix before merging?"

This skill is designed for pre-merge review workflows where changes need to be validated against best practices before requesting human review.

## Code Review Workflow

### Step 1: Understand the Scope

Ask clarifying questions if needed:
- What is the base branch? (default: `main`)
- Are there specific areas of concern?
- Should the review focus on particular aspects (security, performance, etc.)?

### Step 2: Get the Changes

Use git commands to extract changes between branches:

```bash
# Get current branch name
git rev-parse --abbrev-ref HEAD

# Get list of changed files
git diff --name-only main...HEAD

# Get diff statistics
git diff --stat main...HEAD

# Get full diff
git diff main...HEAD

# Get diff for specific file
git diff main...HEAD -- path/to/file.py

# Compare against different base branch
git diff develop...HEAD
```

These commands show:
- Current branch name
- List of changed files
- Summary statistics (lines added/removed per file)
- Full git diff content

### Step 3: Analyze the Changes

Review the diff systematically using the reference checklists:

1. **Code Quality** (`references/code-quality-checklist.md`)
   - Readability and maintainability
   - Code structure and organization
   - Framework-specific best practices (Django, React)
   - Testing coverage and quality
   - Documentation

2. **Security** (`references/security-patterns.md`)
   - Authentication and authorization
   - Input validation and sanitization
   - SQL injection, XSS, command injection risks
   - Sensitive data handling
   - Dependency vulnerabilities

3. **Performance** (`references/performance-checklist.md`)
   - Database query optimization (N+1 problems, indexes)
   - Frontend performance (re-renders, code splitting, bundle size)
   - Caching strategies
   - Resource usage

4. **Architecture** (`references/architecture-patterns.md`)
   - Design principles (SOLID, DRY, KISS, YAGNI)
   - Design pattern usage
   - Code organization
   - Anti-patterns

### Step 4: Prioritize Findings

Categorize issues by severity:

🔴 **Critical Issues** - Must fix before merging
- Security vulnerabilities
- Breaking bugs
- Data loss risks
- Authentication/authorization bypasses

🟡 **Important Issues** - Should fix before merging
- Performance problems
- Code quality issues
- Missing error handling
- Poor architecture decisions

🟢 **Suggestions** - Nice to have
- Minor refactoring opportunities
- Documentation improvements
- Best practice recommendations
- Future optimization ideas

### Step 5: Generate Review Report

Use the `assets/review-template.md` as a structure for the review. Customize it with:

1. **Summary** - Brief overview of changes and assessment
2. **Critical Issues** - Security and bugs (with file:line references)
3. **Important Issues** - Quality, performance, architecture concerns
4. **Suggestions** - Best practices and improvements
5. **Positive Observations** - Highlight what was done well
6. **Testing Notes** - Coverage and test quality assessment
7. **Recommendation** - APPROVED / APPROVED WITH COMMENTS / CHANGES REQUESTED / BLOCKED
8. **Next Steps** - Clear action items

Always include specific file paths and line numbers for issues (e.g., `src/models.py:42`).

## Review Guidelines

### Be Constructive
- Focus on improving the code, not criticizing the author
- Explain *why* something is an issue and *how* to fix it
- Acknowledge good practices when you see them
- Provide code examples for suggested changes

### Be Specific
- Reference exact file paths and line numbers
- Quote the problematic code
- Suggest concrete alternatives
- Link to relevant documentation when helpful

### Be Balanced
- Don't nitpick on style if linters handle it
- Focus on meaningful issues
- Consider the context and trade-offs
- Recognize when "good enough" is appropriate

### Be Efficient
- Group related issues together
- Don't repeat the same issue multiple times
- Prioritize high-impact feedback
- Keep the review focused and actionable

## Framework-Specific Considerations

### Django/Python
- Check for N+1 query problems (missing `select_related`/`prefetch_related`)
- Verify proper serializer validation
- Check migrations are included for model changes
- Ensure permissions and authentication on endpoints
- Look for SQL injection risks in raw queries
- Verify proper error handling and logging

### React/TypeScript
- Check for unnecessary re-renders
- Verify proper TypeScript types (no `any`)
- Look for missing loading/error states
- Check accessibility (aria attributes)
- Verify form validation (both client and server)
- Look for performance issues (large lists without virtualization)

### Full-Stack
- Verify security on both frontend and backend
- Check API contracts match between frontend and backend
- Ensure error handling across the stack
- Verify data validation on both sides

## Common Pitfalls to Watch For

### Security
- Hardcoded secrets or API keys
- Missing authentication/authorization checks
- SQL injection via string concatenation
- XSS via `dangerouslySetInnerHTML` without sanitization
- Missing CSRF protection
- Exposed sensitive data in logs or errors

### Performance
- N+1 database queries
- Missing pagination on list endpoints
- Large bundle sizes
- Unnecessary API calls
- Inefficient algorithms
- Missing indexes on queried fields

### Code Quality
- Functions longer than 50-100 lines
- Deeply nested conditionals (>3-4 levels)
- Duplicated code
- Poor naming (unclear variables/functions)
- Missing error handling
- Commented-out code without explanation

### Testing
- Missing tests for new functionality
- Tests that don't actually test behavior
- Brittle tests (testing implementation details)
- Missing edge case coverage
- Tests without assertions

## Example Review Flow

1. Run `git diff --name-only main...HEAD` to see what changed
2. Identify file types: Backend (Python), Frontend (TypeScript/React), Tests, Config
3. For each changed file, read the diff carefully
4. Check against relevant checklists in `references/`
5. Note issues with severity level and specific location
6. Compile findings into structured report using the template
7. Provide clear recommendation and next steps

## Resources

### references/code-quality-checklist.md
Comprehensive checklist for code quality including readability, maintainability, framework-specific patterns (Django, React), and testing standards.

### references/security-patterns.md
Security checklist covering authentication, authorization, input validation, data protection, common vulnerabilities (SQL injection, XSS, CSRF), and framework-specific security concerns.

### references/performance-checklist.md
Performance optimization checklist for database queries, backend code, frontend rendering, bundle size, caching, and monitoring.

### references/architecture-patterns.md
Design principles (SOLID, DRY, KISS, YAGNI), common design patterns, code organization best practices, and anti-patterns to avoid.

### assets/review-template.md
Template for structured code review reports with sections for summary, critical issues, important issues, suggestions, positive observations, testing notes, and recommendations.
