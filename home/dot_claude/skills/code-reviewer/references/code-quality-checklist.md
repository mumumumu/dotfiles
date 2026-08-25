# Code Quality Checklist

## General Code Quality

### Readability
- [ ] Code is self-documenting with clear variable and function names
- [ ] Complex logic has explanatory comments
- [ ] Functions are focused and do one thing well
- [ ] Consistent formatting and style (follows project conventions)
- [ ] No commented-out code (remove or explain why it's kept)

### Maintainability
- [ ] Functions are reasonably sized (ideally < 50 lines)
- [ ] No excessive nesting (max 3-4 levels)
- [ ] DRY principle followed (no significant code duplication)
- [ ] Magic numbers/strings extracted to named constants
- [ ] Error messages are clear and actionable

### Code Structure
- [ ] Appropriate use of abstractions
- [ ] Separation of concerns maintained
- [ ] Dependencies are minimized and explicit
- [ ] Code is modular and reusable where appropriate

## Python/Django Specific

### Django Models
- [ ] Model field names are descriptive and follow conventions
- [ ] Appropriate use of indexes for frequently queried fields
- [ ] `__str__` method defined for all models
- [ ] Meta class properly configured (ordering, verbose_name, etc.)
- [ ] Foreign keys have appropriate `on_delete` behavior
- [ ] Migrations are clean and reversible

### Django Views/ViewSets
- [ ] Appropriate permissions and authentication classes
- [ ] Input validation using serializers
- [ ] Queryset optimization (select_related, prefetch_related)
- [ ] Pagination implemented for list endpoints
- [ ] Proper HTTP status codes returned
- [ ] Error handling is comprehensive

### Python Code
- [ ] Type hints used where appropriate
- [ ] Docstrings for public functions/classes
- [ ] No bare `except:` clauses
- [ ] Context managers used for resource management
- [ ] List comprehensions used appropriately (not overly complex)
- [ ] F-strings used for string formatting (Python 3.6+)

### Celery Tasks
- [ ] Tasks are idempotent where possible
- [ ] Appropriate retry logic and error handling
- [ ] Task names are descriptive
- [ ] Heavy operations are properly chunked
- [ ] Task timeout configured if needed

## TypeScript/React Specific

### React Components
- [ ] Components are focused and single-purpose
- [ ] Props are properly typed with TypeScript interfaces
- [ ] useState/useEffect used correctly (proper dependencies)
- [ ] No unnecessary re-renders (useMemo, useCallback where needed)
- [ ] Accessibility attributes included (aria-*, role, etc.)
- [ ] Error boundaries implemented for critical components

### TypeScript Code
- [ ] No use of `any` type (use `unknown` or proper types)
- [ ] Interfaces/types defined for all data structures
- [ ] Proper null/undefined handling
- [ ] Enums used for sets of related constants
- [ ] Type guards used where appropriate

### React Query (TanStack Query)
- [ ] Query keys are properly structured and consistent
- [ ] Stale time and cache time configured appropriately
- [ ] Error and loading states handled
- [ ] Optimistic updates used where appropriate
- [ ] Mutations properly invalidate related queries

### shadcn/ui Usage
- [ ] Components used from `app/components/ui/` as intended
- [ ] Customizations made directly to component source
- [ ] Variants defined using `cva` pattern
- [ ] Radix UI primitives used for accessibility
- [ ] Tailwind classes used for styling (no inline styles)

### Forms
- [ ] React Hook Form used for form state
- [ ] Zod schemas defined for validation
- [ ] Form fields use shadcn/ui form components
- [ ] Error messages are user-friendly
- [ ] Loading states shown during submission

## Testing

### Test Coverage
- [ ] New features have corresponding tests
- [ ] Edge cases are tested
- [ ] Error conditions are tested
- [ ] Happy path and sad path both covered

### Test Quality
- [ ] Tests are isolated and independent
- [ ] Tests use factories/fixtures appropriately (factory-boy for Python)
- [ ] Test names clearly describe what is being tested
- [ ] Assertions are specific and meaningful
- [ ] No test pollution (proper setup/teardown)

### Frontend Testing
- [ ] Components tested with React Testing Library
- [ ] User interactions tested (not implementation details)
- [ ] MSW handlers used for API mocking
- [ ] Accessibility tested (screen reader friendly)

### Backend Testing
- [ ] Pytest used with proper fixtures
- [ ] Database transactions rolled back between tests
- [ ] API endpoints tested with DRF test client
- [ ] Permissions and authentication tested

## Documentation

### Code Documentation
- [ ] Public APIs documented
- [ ] Complex algorithms explained
- [ ] Non-obvious decisions justified with comments
- [ ] TODO comments include ticket numbers or context

### API Documentation
- [ ] New endpoints follow REST conventions
- [ ] Request/response examples clear
- [ ] Error responses documented
- [ ] Authentication requirements specified

## Configuration & Dependencies

### Environment Variables
- [ ] New env vars added to .env.non-prod-defaults
- [ ] Documented in .env.local-override.example
- [ ] No secrets in committed code
- [ ] Sensible defaults provided where possible

### Dependencies
- [ ] New dependencies justified and minimal
- [ ] Dependency versions pinned appropriately
- [ ] No unused dependencies
- [ ] Dependencies added to proper requirements file (Poetry) or package.json

## Git & Version Control

### Commits
- [ ] Commit messages are clear and descriptive
- [ ] Commits are logical units of work
- [ ] No merge conflicts
- [ ] No debugging code committed (console.log, pdb, etc.)

### Migrations
- [ ] Migration files included for model changes
- [ ] Migrations are tested and reversible
- [ ] No conflicts with existing migrations
- [ ] Data migrations include both forward and reverse operations
