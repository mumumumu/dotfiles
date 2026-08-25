# Security Checklist

## Authentication & Authorization

### Django Authentication
- [ ] Authentication required for sensitive endpoints
- [ ] Permissions properly configured on ViewSets
- [ ] No hardcoded credentials or API keys
- [ ] Password validation enabled (Django's AUTH_PASSWORD_VALIDATORS)
- [ ] Session timeout configured appropriately
- [ ] JWT tokens have reasonable expiration times

### Authorization
- [ ] User permissions checked before operations
- [ ] Object-level permissions enforced where needed
- [ ] Admin-only operations properly protected
- [ ] Impersonation logged and auditable
- [ ] Role-based access control (RBAC) properly implemented

## Input Validation & Sanitization

### General Input Validation
- [ ] All user input validated (never trust client-side validation alone)
- [ ] Serializers used for API input validation
- [ ] File uploads validated (type, size, content)
- [ ] URL parameters sanitized
- [ ] Form data validated with proper schemas (Zod for frontend, DRF serializers for backend)

### SQL Injection Prevention
- [ ] Django ORM used (no raw SQL unless necessary)
- [ ] If raw SQL used, parameters are properly escaped
- [ ] No string concatenation for queries
- [ ] Query filters validated and sanitized

### Cross-Site Scripting (XSS)
- [ ] React's automatic escaping utilized (no dangerouslySetInnerHTML unless necessary)
- [ ] If dangerouslySetInnerHTML used, content is sanitized (DOMPurify)
- [ ] User-generated content properly escaped in templates
- [ ] Django template auto-escaping not disabled
- [ ] Content-Security-Policy headers configured

### Command Injection
- [ ] No shell=True in subprocess calls unless absolutely necessary
- [ ] User input never passed directly to shell commands
- [ ] Use subprocess with list arguments, not string
- [ ] Validate and sanitize any command-line arguments

## Data Protection

### Sensitive Data Handling
- [ ] No sensitive data in logs (passwords, tokens, PII)
- [ ] Secrets stored in environment variables, not code
- [ ] Database fields encrypted where appropriate
- [ ] PII minimized and retention policies followed
- [ ] Credit card data never stored (use tokenization)

### Encryption
- [ ] HTTPS enforced in production
- [ ] Database connections encrypted (RDS SSL)
- [ ] S3 buckets encrypted at rest
- [ ] Password hashing uses strong algorithms (bcrypt, argon2)
- [ ] No weak cryptographic algorithms (MD5, SHA1 for passwords)

### API Keys & Tokens
- [ ] API keys not exposed in client-side code
- [ ] Tokens invalidated after logout
- [ ] Refresh token rotation implemented
- [ ] Rate limiting on token endpoints
- [ ] API keys have appropriate scopes/permissions

## Django-Specific Security

### Django Settings
- [ ] DEBUG = False in production
- [ ] SECRET_KEY kept secret and rotated periodically
- [ ] ALLOWED_HOSTS properly configured
- [ ] SECURE_SSL_REDIRECT enabled in production
- [ ] SESSION_COOKIE_SECURE = True in production
- [ ] CSRF_COOKIE_SECURE = True in production
- [ ] SECURE_HSTS_SECONDS configured

### CSRF Protection
- [ ] CSRF tokens used for state-changing operations
- [ ] CSRF exempt decorator only used when necessary and documented
- [ ] API endpoints using token auth have CSRF appropriately configured

### Django Admin
- [ ] Admin panel not exposed at /admin/ in production (custom URL)
- [ ] Strong passwords enforced for admin users
- [ ] Admin access logged and monitored
- [ ] Admin session timeout configured

## Frontend Security

### React Security
- [ ] No eval() or Function() constructor used
- [ ] localStorage/sessionStorage used carefully (no sensitive data)
- [ ] postMessage validated for origin
- [ ] Third-party scripts loaded from trusted CDNs only
- [ ] SRI (Subresource Integrity) used for external resources

### API Communication
- [ ] API calls use HTTPS
- [ ] Authentication tokens stored securely (httpOnly cookies preferred)
- [ ] No sensitive data in URL parameters (use POST body)
- [ ] CORS configured properly (not wildcard * in production)

### Form Security
- [ ] Rate limiting on form submissions
- [ ] Honeypot fields or CAPTCHA for public forms
- [ ] File upload restrictions enforced
- [ ] Client-side validation not relied upon for security

## Third-Party Dependencies

### Dependency Management
- [ ] Dependencies regularly updated
- [ ] Known vulnerabilities checked (npm audit, safety)
- [ ] Dependencies from trusted sources only
- [ ] Minimal dependencies (avoid dependency bloat)
- [ ] License compliance verified

### API Integrations
- [ ] Third-party API keys properly secured
- [ ] Webhook signatures validated (Twilio, Postmark, etc.)
- [ ] API rate limits respected
- [ ] Fallback behavior for API failures
- [ ] Third-party data validated and sanitized

## Infrastructure Security

### AWS Security
- [ ] IAM roles follow principle of least privilege
- [ ] S3 buckets not publicly accessible unless intended
- [ ] Security groups properly configured (minimal ports open)
- [ ] RDS databases in private subnets
- [ ] CloudWatch alerts configured for suspicious activity

### Environment Configuration
- [ ] Secrets not in version control (.env files gitignored)
- [ ] Production secrets different from development
- [ ] Environment variables validated at startup
- [ ] No default/weak passwords in any environment

## Error Handling & Logging

### Error Information Disclosure
- [ ] Detailed error messages not exposed to users in production
- [ ] Stack traces not shown to end users
- [ ] Error logging includes context but not sensitive data
- [ ] 404 pages don't leak information about application structure

### Logging Security
- [ ] Security events logged (failed auth, permission denials)
- [ ] Logs include enough context for investigation
- [ ] Log injection prevented (user input sanitized in logs)
- [ ] Logs stored securely and access controlled
- [ ] PII redacted or masked in logs

## Specific Vulnerability Checks

### Common Django Vulnerabilities
- [ ] No pickle deserialization of untrusted data
- [ ] querysets properly filtered by user permissions
- [ ] File upload paths not user-controlled
- [ ] Email header injection prevented
- [ ] Open redirect vulnerabilities checked

### Common React Vulnerabilities
- [ ] No href="javascript:" links
- [ ] window.location not set from user input without validation
- [ ] React ref not used to access or modify DOM in unsafe ways
- [ ] Avoid innerHTML, use textContent or React rendering

### LLM-Specific Security
- [ ] Prompt injection attacks considered and mitigated
- [ ] User input to LLMs sanitized and validated
- [ ] LLM outputs validated before use
- [ ] Rate limiting on LLM-powered features
- [ ] Costs monitored to prevent abuse

## Data Privacy & Compliance

### GDPR/Privacy
- [ ] User consent obtained for data collection
- [ ] Data retention policies implemented
- [ ] User data export functionality available
- [ ] User data deletion functionality available
- [ ] Privacy policy accurate and up-to-date

### Audit Trail
- [ ] Sensitive operations logged with user ID and timestamp
- [ ] Audit logs immutable and tamper-evident
- [ ] Admin actions logged and reviewable
- [ ] Data access tracked for compliance
