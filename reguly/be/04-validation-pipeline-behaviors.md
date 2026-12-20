## BE · Validation & Pipeline Behaviors

- Validate input with **FluentValidation** at the Command/Query boundary via a MediatR `ValidationBehavior` — **not** inside handlers.
- Put cross-cutting concerns in **MediatR pipeline behaviors** (validation, logging, performance, transaction) instead of repeating them in handlers.
- Propagate `CancellationToken` end-to-end: `mediator.Send(..., ct)` → handler → repository method → Dapper command.
