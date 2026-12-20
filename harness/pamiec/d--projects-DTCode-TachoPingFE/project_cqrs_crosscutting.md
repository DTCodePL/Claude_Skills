---
name: project_cqrs_crosscutting
description: "BE CQRS conventions + cross-cutting (ValidationBehavior, GlobalExceptionHandler/ProblemDetails); controllers must NOT touch repositories"
metadata: 
  node_type: memory
  type: project
  originSessionId: 2662e518-478d-4df1-ae0c-183a823cbe4f
---

Refactor 2026-06-07: `AuthorizationController` + `PaymentsController` were moved to strict CQRS (they previously called repositories/P24 client/hasher directly). **Rule going forward: controllers are thin HTTP adapters** — inject only `IMediator` (+ `IAuthSessionManager` for cookies and `ISessionService` for HttpContext reads like `GetUserIdFromToken`/`GetUserLanguageCode`/`CreateToken`). NO repositories, `IPasswordHasher`, `IPrzelewy24Client`, `IOptions`, `ITurnstileVerificationService`, `IProjectLogger`, manual `requestValidator.ValidateAsync`, or `try/catch` in controllers.

Pattern (already used project-wide): `Commands/{Feature}/{Name}/{Name}Command.cs` + `{Name}CommandHandler.cs`, `Queries/...`; handlers inject repositories/domain services; errors via exceptions. MediatR auto-registers handlers; FluentValidation auto-registers validators (`AddValidatorsFromAssembly`). Void commands use non-generic `IRequest` + `IRequestHandler<T>` with `Task Handle`.

Cross-cutting added this refactor:
- **`Common/Behaviors/ValidationBehavior.cs`** — MediatR `IPipelineBehavior` running `IValidator<TRequest>`; throws `ValidationException`. Registered in `Startup` after `AddMediatR`. Validators target the COMMAND (e.g. `CheckoutCommandValidator`), not the request DTO.
- **`Middleware/GlobalExceptionHandler.cs`** (`IExceptionHandler`) + `AddProblemDetails()` + `AddExceptionHandler<>()` + `app.UseExceptionHandler()` (replaced `UseDeveloperExceptionPage`). Maps `AppException`→(StatusCode, Code), `ValidationException`→400, `RecordNotFoundException`→404, else→500 (logged). Writes `ProblemDetails` with `code` at root.
- **`Exceptions/AppException.cs`** — base `(int StatusCode, string? Code, string message)`; derived: TurnstileFailed(400/TURNSTILE_FAILED), InvalidCredentials(400), AccountNotActive(401), UserBlocked(403/USER_BLOCKED), EmailAlreadyInUse(409/EMAIL_ALREADY_IN_USE), RecurringConsentRequired(400/RECURRING_REQUIRED), PaymentsUnavailable(503/PAYMENTS_UNAVAILABLE), InvalidOrExpiredOtp(400/INVALID_OR_EXPIRED_OTP), InvalidClaim(401), RefreshTokenInvalid(401), InvalidOrExpiredToken(400).

**Why email-uniqueness/turnstile/recurring are explicit handler checks (not FluentValidation):** they must map to specific status+`code` (409/`EMAIL_ALREADY_IN_USE`, 400/`TURNSTILE_FAILED`, 400/`RECURRING_REQUIRED`); FluentValidation failures all collapse to plain 400.

**FE error contract (do NOT break):** the Angular FE reads ONLY `err.status` and `err.error.code` (never the body shape). Keep statuses + `code` stable. See [[project_checkout_pay_first_staging]].

Gotcha: a handler under namespace `TachoPingBE.Commands.Auth.*` cannot `new SendAccountActivationEmailCommand(...)` after `using ...SendAccountActivationEmailCommand;` — the sibling namespace shadows the type (CS0118). Use a `using X = ...SendAccountActivationEmailCommand.SendAccountActivationEmailCommand;` alias.
