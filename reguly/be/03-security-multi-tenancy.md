## BE · Security & Multi-Tenancy

- Derive the tenant identifier from the **authenticated context** (token claims) — never trust a tenant id supplied in the request body, route, or query (e.g. a tenant/company id field).
- **Scope every read and write to the current tenant.** No query or command may return or mutate data belonging to another tenant; filter by the tenant id on every data-access call.
- Enforce authorization before acting: required role/permission, resource ownership, and a valid (non-expired) token. Reject cross-tenant or unauthorized access with the appropriate status — never by silently returning empty data.
- A missing or malformed identity fails with 401, never with a default or zero.
- Every controller action carries an explicit `[Authorize]` or `[AllowAnonymous]`; a guard test fails when an action carries neither. A new public endpoint is a deliberate decision recorded by adding it to the list in the test.
- A resource of another account or tenant gets exactly the response of a missing one — by default 404 with the domain's not-found code — never data, an empty result or a 403 that confirms it exists.
