# Performance Checklist

## Database Performance

### Query Optimization
- [ ] N+1 query problems eliminated (use select_related/prefetch_related)
- [ ] Appropriate database indexes on frequently queried fields
- [ ] Bulk operations used instead of loops (bulk_create, bulk_update)
- [ ] Unnecessary queries eliminated (check Django Debug Toolbar)
- [ ] Query results limited with slicing or pagination
- [ ] Database connection pooling configured

### Model Optimization
- [ ] only() and defer() used to limit fields when appropriate
- [ ] Aggregations done in database, not Python
- [ ] Count queries optimized (avoid .count() on large querysets)
- [ ] Exists checks use .exists() not len() or .count()
- [ ] Database-level constraints used where appropriate

### Caching Strategy
- [ ] Frequently accessed data cached (Redis)
- [ ] Cache keys are descriptive and versioned
- [ ] Cache invalidation strategy defined
- [ ] Cache timeout configured appropriately
- [ ] Avoid caching user-specific data in shared cache

## Backend Performance

### Django Views/APIs
- [ ] Heavy computations moved to Celery tasks
- [ ] Response data minimized (only necessary fields)
- [ ] Pagination implemented for list endpoints
- [ ] Compression enabled for responses (gzip)
- [ ] Static files served from CDN, not Django

### Celery Tasks
- [ ] Long-running tasks broken into smaller chunks
- [ ] Tasks designed to be idempotent
- [ ] Appropriate queue prioritization
- [ ] Task results cleaned up (CELERY_RESULT_EXPIRES)
- [ ] Batch processing used where applicable

### Python Code
- [ ] List comprehensions used instead of loops where appropriate
- [ ] Generator expressions used for large datasets
- [ ] Avoid repeated calculations (cache in variable)
- [ ] String concatenation uses join() for multiple strings
- [ ] Context managers close resources properly

### File Handling
- [ ] Large files processed in chunks, not loaded entirely
- [ ] File uploads stream to S3, not through Django memory
- [ ] Temporary files cleaned up after processing
- [ ] File operations use context managers
- [ ] Appropriate file size limits enforced

## Frontend Performance

### React Component Performance
- [ ] Unnecessary re-renders prevented (React.memo, useMemo, useCallback)
- [ ] Large lists virtualized (react-window, react-virtuoso)
- [ ] Heavy computations memoized with useMemo
- [ ] Effect dependencies properly specified (no unnecessary effects)
- [ ] Keys used correctly in lists (stable, unique identifiers)

### Code Splitting & Lazy Loading
- [ ] Route-based code splitting implemented
- [ ] Large components lazy loaded with React.lazy
- [ ] Dynamic imports used for heavy libraries
- [ ] Below-the-fold content loaded lazily
- [ ] Third-party scripts loaded asynchronously

### Bundle Optimization
- [ ] Tree shaking enabled (no unused code)
- [ ] Bundle size monitored and kept reasonable
- [ ] Heavy dependencies evaluated for lighter alternatives
- [ ] Source maps disabled in production (or external)
- [ ] Proper import strategies (no `import * from`)

### Asset Optimization
- [ ] Images optimized and compressed
- [ ] Appropriate image formats (WebP with fallbacks)
- [ ] Responsive images with srcset
- [ ] SVGs used for icons where possible
- [ ] Fonts subset and preloaded

### Network Optimization
- [ ] API calls debounced or throttled where appropriate
- [ ] Unnecessary API calls eliminated
- [ ] Request batching implemented where possible
- [ ] Optimistic updates used for better UX
- [ ] Stale-while-revalidate caching strategy (React Query)

### React Query Optimization
- [ ] Stale time configured appropriately
- [ ] Cache time set based on data volatility
- [ ] Background refetching configured sensibly
- [ ] Query data normalized to avoid duplication
- [ ] Infinite queries used for paginated lists

## Rendering Performance

### Initial Load Performance
- [ ] Critical CSS inlined
- [ ] Non-critical CSS loaded asynchronously
- [ ] JavaScript deferred or async where possible
- [ ] Preconnect/prefetch hints for external resources
- [ ] Service worker configured for offline support

### Runtime Performance
- [ ] Avoid layout thrashing (batch DOM reads/writes)
- [ ] Use requestAnimationFrame for animations
- [ ] CSS animations preferred over JavaScript
- [ ] Transform and opacity used for smooth animations
- [ ] Intersection Observer used for scroll-based features

### State Management
- [ ] Global state minimized (use React Query for server state)
- [ ] Context providers properly scoped (not entire app)
- [ ] State updates batched where possible
- [ ] Derived state computed, not stored
- [ ] State normalized to avoid deep nesting

## Infrastructure Performance

### CDN & Caching
- [ ] Static assets served from CDN (CloudFront)
- [ ] Cache headers configured appropriately
- [ ] Asset versioning/fingerprinting for cache busting
- [ ] Brotli or gzip compression enabled
- [ ] Browser caching leveraged for static assets

### Server Configuration
- [ ] ECS auto-scaling configured based on metrics
- [ ] ALB health checks properly configured
- [ ] Connection timeouts set appropriately
- [ ] Keep-alive connections enabled
- [ ] Request queuing monitored

### Database Scaling
- [ ] Read replicas used for read-heavy workloads
- [ ] Connection pooling configured (pgBouncer)
- [ ] Slow query log monitored
- [ ] Database instance sized appropriately
- [ ] Indexes maintained and optimized

## Monitoring & Metrics

### Performance Monitoring
- [ ] Core Web Vitals tracked (LCP, FID, CLS)
- [ ] API response times monitored (Datadog)
- [ ] Database query performance tracked
- [ ] Celery task execution times measured
- [ ] Error rates monitored (Sentry)

### Resource Monitoring
- [ ] CPU and memory usage tracked
- [ ] Disk I/O monitored
- [ ] Network bandwidth measured
- [ ] Redis memory usage tracked
- [ ] S3 request metrics reviewed

### User Experience Metrics
- [ ] Time to interactive measured
- [ ] Page load times tracked
- [ ] API error rates monitored
- [ ] User session length analyzed
- [ ] Conversion funnel performance measured

## LLM-Specific Performance

### OpenAI API Optimization
- [ ] Prompts concise and well-structured
- [ ] Token usage minimized where possible
- [ ] Streaming responses used for better UX
- [ ] Response caching implemented for identical prompts
- [ ] Rate limiting respected and handled gracefully

### Document Processing
- [ ] Large documents chunked appropriately
- [ ] Parallel processing used for multiple documents
- [ ] LlamaParse results cached
- [ ] Extraction limited to necessary information
- [ ] Timeout configured for long-running operations

### Langfuse Tracing
- [ ] Traces include relevant context but not excessive data
- [ ] Sampling used for high-volume operations
- [ ] Trace data retention configured
- [ ] Performance impact of tracing minimized

## Common Performance Anti-Patterns

### Backend Anti-Patterns
- [ ] No queries in loops (use select_related/prefetch_related)
- [ ] No synchronous I/O in request handlers (use Celery)
- [ ] No loading entire queryset into memory (.all())
- [ ] No repeated database hits for same data
- [ ] No unindexed foreign key lookups

### Frontend Anti-Patterns
- [ ] No unnecessary useEffect hooks
- [ ] No inline function definitions in render
- [ ] No anonymous functions in JSX (causes re-renders)
- [ ] No premature optimization (measure first)
- [ ] No blocking the main thread with heavy computation

### General Anti-Patterns
- [ ] No premature optimization without profiling
- [ ] No micro-optimizations that hurt readability
- [ ] No ignoring "good enough" performance
- [ ] No over-engineering for scale not needed yet
