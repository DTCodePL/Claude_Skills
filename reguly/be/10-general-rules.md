## BE · General Rules

- NEVER use `var` — always declare explicit types (e.g. `string sqlQuery`, `OrderDAO order`). This applies everywhere: local variables, loop variables, `using` declarations, `out` parameters, and tuple deconstruction. Enforced by `.editorconfig` (IDE0007/IDE0008 = error) at build time. The single language-level exception is anonymous types (`new { ... }`), which cannot be named — those are not flagged by the analyzer either.
- Use `async`/`await` throughout — no `.Result` or `.Wait()`.
- Never catch and swallow exceptions silently.
- Keep handlers focused on one operation — no handler should do two unrelated things. If a handler branches into multiple independent flows (e.g. dispatching on an event/webhook type, or three unrelated purchase paths), split it into a thin dispatcher plus one handler per flow.
- Do not add DTOs, parameters, or DAOs that are not used by any handler or repository method.
- **Use `record` types for Commands and Queries** (immutable requests) — not `class`. This is the standard for all new Commands/Queries.
- Enable nullable reference types; treat warnings as errors (`TreatWarningsAsErrors=true` in `Directory.Build.props`, repo-wide).
- Map `request → Command/Query` and `DAO → response model` explicitly; a DAO must never leak to the API surface.
- Paginate list endpoints and avoid N+1 queries.
- Always declare explicit access modifiers (`public`/`protected`/`private`) on every class/struct member — fields, properties, methods, constructors. Interface members carry no `public`: they are public by definition. `.editorconfig` (`dotnet_style_require_accessibility_modifiers = for_non_interface_members:error`, IDE0040) enforces modifiers outside interfaces; the missing `public` in an interface is a convention guarded in review.
- One top-level type per file: every class, record, struct, interface, enum and delegate has its own `{TypeName}.cs` — with no exception for an interface paired with its sole implementation (owner, 2026-11-20: one class, enum, interface or object per file).
