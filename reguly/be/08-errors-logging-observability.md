## BE · Errors, Logging & Observability

- Map exceptions to a consistent HTTP contract via global exception-handling middleware (**ProblemDetails**). Never swallow exceptions; never leak raw exception details to clients.
- Use structured logging (**Serilog**) plus the monitoring SDK (**Sentry**); attach a correlation id per request.
- **Never log PII or secrets** (tokens, API keys, certificates, payment data).
