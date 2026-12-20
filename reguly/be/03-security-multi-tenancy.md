## BE · Security & Multi-Tenancy

- Derive the caller's identity from the **authenticated context** (token or session claims) — never trust an identity or tenant id supplied in the request body, route, or query (e.g. a tenant/company id field).
- **In a multi-tenant system, scope every read and write to the current tenant.** No query or command may return or mutate data belonging to another tenant; filter by the tenant id on every data-access call. A single-tenant project says so in its facts.
- Enforce authorization before acting: required role/permission (where the project has roles), resource ownership, and a valid (non-expired) token or session. Reject cross-tenant or unauthorized access with the appropriate status — never by silently returning empty data.
- A missing or malformed identity fails with 401, never with a default or zero.
- Every controller action carries an explicit `[Authorize]` or `[AllowAnonymous]`. Where the project has a guard test (its facts name it), it fails when an action carries neither; a new public endpoint is a deliberate decision recorded by adding it to the list in the test. Without one, review enforces the marker.
- A resource of another account or tenant gets exactly the response of a missing one — by default 404 with the domain's not-found code — never data, an empty result or a 403 that confirms it exists.
