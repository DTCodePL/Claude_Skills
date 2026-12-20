## BE · Errors, Logging & Observability

- Map exceptions to a consistent HTTP contract via global exception-handling middleware (**ProblemDetails**). Never swallow exceptions; never leak raw exception details to clients.
- Use structured logging and attach a correlation id per request; report errors to the project's monitoring SDK where it has one. The logger and the SDK are named in the project's facts.
- **Never log PII or secrets** (tokens, API keys, certificates, payment data).
