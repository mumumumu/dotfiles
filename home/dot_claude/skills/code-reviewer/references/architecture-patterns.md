# Architecture & Design Patterns

## General Design Principles

### SOLID Principles
- [ ] Single Responsibility: Each class/function does one thing
- [ ] Open/Closed: Open for extension, closed for modification
- [ ] Liskov Substitution: Subtypes substitutable for base types
- [ ] Interface Segregation: Specific interfaces over general
- [ ] Dependency Inversion: Depend on abstractions, not concretions

### DRY (Don't Repeat Yourself)
- [ ] Extract repeated logic to functions/utilities
- [ ] Use base classes or mixins for shared behavior
- [ ] Custom hooks for repeated React logic
- [ ] Configuration centralized, not duplicated

### KISS (Keep It Simple, Stupid)
- [ ] Simplest solution that works
- [ ] Avoid premature optimization
- [ ] No over-engineering
- [ ] Clear and straightforward code
- [ ] Complexity justified with comments

### YAGNI (You Aren't Gonna Need It)
- [ ] No features built before they're needed
- [ ] No speculative generalization
- [ ] Build for current requirements
- [ ] Refactor when patterns emerge

## Django/Python Architecture

### Model Design
- [ ] Fat models, thin views (business logic in models)
- [ ] Abstract base classes for shared behavior
- [ ] Custom managers for common queries
- [ ] Model methods for business logic
- [ ] Avoid putting complex logic in views

### API Design
- [ ] RESTful principles followed
- [ ] Consistent URL structure
- [ ] Proper HTTP methods (GET, POST, PUT, PATCH, DELETE)
- [ ] ViewSets used for CRUD operations
- [ ] Proper HTTP status codes returned

### Serializer Patterns
- [ ] Read and write serializers separated when needed
- [ ] Nested serializers for related objects
- [ ] SerializerMethodField for computed fields
- [ ] Validation in validate_<field> or validate()
- [ ] to_representation() for custom output formatting

### Service Layer Pattern
- [ ] Complex business logic in service classes/functions
- [ ] Services orchestrate multiple models/operations
- [ ] Views/endpoints delegate to services
- [ ] Services are testable independently

### Task Queue Pattern (Celery/Background Jobs)
- [ ] Long-running operations asynchronous
- [ ] Tasks accept primitives, not model instances
- [ ] Task retries configured appropriately
- [ ] Tasks are idempotent where possible
- [ ] Error handling and logging included

## React/TypeScript Architecture

### Component Architecture
- [ ] Components follow single responsibility principle
- [ ] Clear separation: UI components vs. domain components
- [ ] Shared hooks extracted to hooks/ directory
- [ ] Composition preferred over inheritance

### State Management
- [ ] Server state managed with data fetching library (React Query, SWR)
- [ ] Local component state with useState
- [ ] Complex local state with useReducer
- [ ] Context for truly global UI state only
- [ ] Avoid prop drilling (use composition or context)

### Form Handling
- [ ] Form library for complex forms (React Hook Form, Formik)
- [ ] Schema validation (Zod, Yup) for type-safe forms
- [ ] Server validation in addition to client-side
- [ ] Error states handled gracefully
- [ ] Loading states during submission

### Data Fetching Patterns
- [ ] Consistent data fetching approach across app
- [ ] Query/cache keys structured and consistent
- [ ] Mutations invalidate related queries/cache
- [ ] Loading and error states handled
- [ ] Optimistic updates for better UX

### TypeScript Patterns
- [ ] Interfaces for data structures
- [ ] Type guards for runtime type checking
- [ ] Generic types for reusable components
- [ ] Avoid `any`, use `unknown` or proper types
- [ ] Discriminated unions for state machines

## Common Design Patterns

### Backend Patterns

**Repository Pattern**
- [ ] Data access abstracted through repositories
- [ ] Business logic separated from data access
- [ ] Easier to test with mock repositories

**Service Pattern**
- [ ] Complex business logic in service classes
- [ ] Services orchestrate multiple models/operations
- [ ] Views/controllers delegate to services

**Factory Pattern**
- [ ] Object creation encapsulated
- [ ] Complex object initialization simplified
- [ ] Used in tests for creating fixtures

**Dependency Injection**
- [ ] Dependencies passed in, not created internally
- [ ] Makes testing easier (can inject mocks)
- [ ] Reduces coupling between components

### Frontend Patterns

**Container/Presentational Pattern**
- [ ] Container components handle logic and data
- [ ] Presentational components handle UI
- [ ] Clear separation of concerns

**Compound Component Pattern**
- [ ] Related components work together
- [ ] Context shares state between components
- [ ] Flexible and composable API

**Custom Hooks Pattern**
- [ ] Reusable logic extracted to hooks
- [ ] Hooks follow React's rules
- [ ] Hooks have single, clear purpose

**Higher-Order Components (HOC)**
- [ ] Cross-cutting concerns (auth, analytics)
- [ ] Component enhancement/decoration
- [ ] Consider hooks as alternative for modern code

## Code Organization

### Backend Organization Principles
- [ ] Related code grouped together (by feature or domain)
- [ ] Clear separation between layers (models, views, services)
- [ ] Shared utilities in common location
- [ ] Tests mirror source structure
- [ ] Configuration separate from code

### Frontend Organization Principles
- [ ] Feature-based or layer-based structure (be consistent)
- [ ] Shared components in common location
- [ ] Routes/pages clearly organized
- [ ] Tests co-located or in parallel structure
- [ ] Type definitions organized and accessible

## Anti-Patterns to Avoid

### Backend Anti-Patterns
- [ ] No god objects (classes doing too much)
- [ ] No circular dependencies
- [ ] No business logic in serializers/forms
- [ ] No ignoring framework conventions
- [ ] No tight coupling between modules

### Frontend Anti-Patterns
- [ ] No prop drilling more than 2-3 levels
- [ ] No giant components (>300 lines)
- [ ] No useEffect for derived state
- [ ] No fetching data in useEffect (use proper data fetching)
- [ ] No premature abstraction

### General Anti-Patterns
- [ ] No premature optimization
- [ ] No over-engineering
- [ ] No reinventing the wheel
- [ ] No copy-paste programming
- [ ] No ignoring existing patterns in the codebase

## Full-Stack Patterns

### Authentication/Authorization
- [ ] Token-based authentication (JWT, session tokens)
- [ ] Secure token storage (httpOnly cookies or secure storage)
- [ ] Token refresh mechanism
- [ ] Permission checks on both frontend and backend
- [ ] Graceful handling of auth failures

### API Communication
- [ ] Consistent error handling
- [ ] Request/response interceptors for common logic
- [ ] Retry logic for transient failures
- [ ] Timeout configuration
- [ ] Request deduplication where appropriate

### File Upload/Download
- [ ] Chunked uploads for large files
- [ ] Progress tracking
- [ ] Error handling and retry
- [ ] Virus scanning/validation
- [ ] Presigned URLs for direct cloud storage upload

### Real-time Communication
- [ ] WebSockets for bidirectional communication
- [ ] Polling as fallback
- [ ] Reconnection logic
- [ ] Message queuing for reliability
- [ ] Heartbeat/keepalive mechanism

## Testing Architecture

### Test Organization
- [ ] Unit tests for business logic
- [ ] Integration tests for workflows
- [ ] E2E tests for critical paths
- [ ] Tests are isolated and independent
- [ ] Test data created via factories/builders

### Testing Patterns
- [ ] Arrange-Act-Assert pattern
- [ ] Given-When-Then for BDD
- [ ] Mock external dependencies
- [ ] Test edge cases and error conditions
- [ ] Descriptive test names

## Performance Patterns

### Database Patterns
- [ ] Eager loading to prevent N+1 queries
- [ ] Pagination for large datasets
- [ ] Database indexes on frequently queried fields
- [ ] Connection pooling
- [ ] Caching frequently accessed data

### Frontend Performance
- [ ] Code splitting by route
- [ ] Lazy loading for below-the-fold content
- [ ] Memoization of expensive computations
- [ ] Virtualization for long lists
- [ ] Debouncing/throttling user input

### Caching Strategy
- [ ] Cache frequently accessed data
- [ ] Cache invalidation strategy defined
- [ ] Appropriate cache TTL
- [ ] Cache keys descriptive and versioned
- [ ] Stale-while-revalidate for better UX

## Error Handling Patterns

### Backend Error Handling
- [ ] Specific exception types for different errors
- [ ] Proper HTTP status codes
- [ ] Error messages are helpful but don't leak sensitive info
- [ ] Logging includes context for debugging
- [ ] Graceful degradation

### Frontend Error Handling
- [ ] Error boundaries for component errors
- [ ] Global error handler for unhandled errors
- [ ] User-friendly error messages
- [ ] Retry mechanisms for transient failures
- [ ] Error reporting/monitoring

## Security Patterns

### Input Validation
- [ ] Validate on both client and server
- [ ] Whitelist validation preferred over blacklist
- [ ] Sanitize user input
- [ ] Use parameterized queries/ORM
- [ ] Validate file uploads

### Authentication & Authorization
- [ ] Authenticate requests
- [ ] Authorize access to resources
- [ ] Principle of least privilege
- [ ] Secure password storage (hashing + salt)
- [ ] Rate limiting on sensitive endpoints

### Data Protection
- [ ] Encrypt sensitive data at rest
- [ ] Use HTTPS for data in transit
- [ ] Secrets in environment variables, not code
- [ ] Minimize sensitive data collection
- [ ] Implement proper session management
