---
name: project_pbi1064_be_architecture_execution
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: b0db065a-36c3-41f4-8b88-5be34fb2da8e
---

Wykonanie planu naprawy architektury BE (zgodność z CLAUDE.md), PBI #1064, na branchu
`feature/1064-faza0-fundament-be` (BE repo, NIE merge do main bez przeglądu). Plan:
`C:\Users\Damian\.claude\plans\kontynuuj-delegated-stroustrup.md`. Każdy commit zielony
(build Release 0/0, DI smoke-test + testy charakteryzujące). Powiązane: [[project_be_architecture_audit]].

**ZROBIONE i zacommitowane** (wcześniej: A DI-test ffea902, B dead-code bda747c, C god-repo split 2a7ce1d, D1 Subscription 950022a):
- **D2a** (9e6096e): OwnerController → CQRS. 11 akcji direct-repo → 6 komend + 5 zapytań; `IOwnerAuthResponseBuilder`;
  bespoke `{code}` → wyjątki domenowe (ContactNoChannel 400, InvalidLanguageId 400, InvoiceNotReady 409,
  FakturowniaUnavailable 502, VehicleLimitReached 422 przygotowany pod D2b). 12 akcji floty NIETKNIĘTE
  (try/catch tłumaczy RecordDuplicationException, którego GlobalExceptionHandler mapuje na 500). Trasy + kody FE-transparent. +14 testów.
- **D3** (519c094): ExternalAuthController → `HandleExternalAuthCallbackCommand` (logika DB rozwiązania konta OAuth).
  Cookie/state/ExchangeCode/AuthSessionManager/redirecty ZOSTAJĄ w kontrolerze; język przekazany z kontrolera (HttpContext niedostępny w handlerze). +6 testów.
- **D4**: AuthorizationController — ZERO zmian. Już wzorcowo cienki (13/13 mediowane, tylko efekty cookie/sesji, które plan dopuszcza w kontrolerze).

Testy łącznie 58/58. GlobalExceptionHandler.Resolve mapuje TYLKO AppException/ValidationException/RecordNotFoundException → reszta 500 (dlatego fleet try/catch musi zostać do D2b).

**ODŁOŻONE świadomie** (nie skasowane — czekają na właściwy moment):
- **D2b** (RESTful reorg tras Owner + fleet id→URL + FE): łamie kontrakt FE (≈23 trasy × 2 repa, zmiana verbów, coordinated deploy),
  wartość CZYSTO estetyczna (zgodność CLAUDE.md/SRP już osiągnięta przez D2a, FE-transparent), a ja NIE mogę sam zbudować FE
  (`npm run build` odpala user — [[feedback_user_runs_build]]) → robić z userem w pętli (FE build + Playwright). FE jest confinowalny do 3 serwisów
  (`owner/invoices/event-log.service.ts`) — komponenty wołają metody serwisu, nie surowe URL.
- **E** (reorg Helpers/ → Common/Helpers/ + re-namespace TokenService→Auth, Logger→Audit): kosmetyka, re-namespace ubikwitalnych typów
  (ISessionService/ITokenHasher/IProjectLogger w dziesiątkach plików), merge-conflict-prone, brak wymogu CLAUDE.md → dedykowany szybki PR tuż przed mergem.

**Faza F** (dekompozycja god-orkiestratorów, TEST-FIRST):
- **F1 `EmailNotificationService` ZROBIONE** (branch feature/1064-faza0-fundament-be). Spec:
  `TachoPingBE/docs/superpowers/specs/2026-07-01-f1-email-notification-decomposition-design.md`.
  Commity: `bbe3abe` (26 testów charakteryzujących = baseline) + `4bffbe7` (dekompozycja).
  Wybór usera: **builder per typ**. 1121-linijkowy god-serwis → cienki dispatcher (11 jednolinijkowców) +
  `EmailComposer` (wspólny potok: Company* vars/render/wysyłka/log-z-maskowaniem/audyt) + 10 czystych builderów
  bez I/O (`Helpers/Email/{Composing,Builders/{Account,Subscription,Shared}}/`) + i18n co-located (konta) /
  współdzielona (subskrypcje, 2 pliki `*Content`). Rejestracja przez konwencję I{Name}; kontrakt
  `IEmailNotificationService` nietknięty (9 konsumentów). Jedyna świadoma zmiana: logi zawsze maskują e-mail.
  Build Release 0/0, DiResolutionTests, 84/84 zielone. GOTCHA: narzędzie Write tworzy pliki LF, a repo ma
  `end_of_line=crlf`+`autocrlf=true` (bloby i tak LF=norma; `dotnet format` lokalnie zgłasza ENDOFLINE do czasu
  smudge przy checkout — nie regresja).
- **F2 `NotificationDispatcherService` ZROBIONE** (budżet SMS = pieniądze). Spec:
  `TachoPingBE/docs/superpowers/specs/2026-07-01-f2-notification-dispatcher-decomposition-design.md`.
  Wybór usera: **pełny split 4 kolaboranci**. Commity: `58ed3f0` (spec) + `545aa35` (MessageBuilder+BudgetEvaluator)
  + `65201c1` (DeliveryProcessor) + `f87a5f3` (DispatchCycle+cienki BackgroundService). God-BackgroundService (401 lin.)
  → cienki lifecycle loop (~50 lin.) resolvujący scoped `INotificationDispatchCycle` co interwał +
  `NotificationBudgetEvaluator` (💰 capy dobowy/miesięczny, granice Warsaw, nowUtc parametrem) +
  `NotificationDeliveryProcessor` (switch outcome + backoff/deadletter/alert + at-least-once try/catch) +
  `NotificationMessageBuilder` (czysty digest) w `Notifications/Dispatch/`. Test-first PRZECIW nowym interfejsom
  (brak szwu w god-klasie); RED-przez-stub blokowany przez warnings-as-error (CS9113 nieużyte parametry ctora) →
  impl 1:1 + GREEN. 24 nowe testy + DI-resolution grafu w DiResolutionTests. 109/109, Release 0/0. Zachowanie 1:1.
- **F3 `ProcessStripeWebhookCommandHandler` ZROBIONE** (763 lin., 7 eventów + idempotencja; NAJWYŻSZE ryzyko). Spec:
  `TachoPingBE/docs/superpowers/specs/2026-07-01-f3-stripe-webhook-decomposition-design.md`. Wybór usera: **pełny split
  7 handlerów**. Commity: `e427e9f` (spec) + `61316cf` (współdzielone: StripeCardService/OwnerSubscriptionEmailSender/
  StripeWebhookMapping) + `221b218` (router + 7 handlerów) + `1b77958` (format). God-handler (763 lin.) → cienki router
  (~90 lin., zostaje IRequestHandler): podpis + idempotencja (WebhookExists / SaveWebhook + wyścig 2601/2627) + switch
  deleguje do 7 handlerów eventów (created+updated→ten sam upserted) w `Commands/Payments/ProcessStripeWebhook/{Events,Shared}/`.
  Test-first przeciw nowym interfejsom. 39 nowych testów: idempotencja/dispatch routera + kwoty/proracja InvoicePaid +
  idempotentny refund/guard HasNewerSettledPayment ChargeRefunded + smoke reszty. Graf DI walidowany istniejącym
  MediatR-sweepem (DiResolutionTests). 148/148, Release 0/0. Zachowanie 1:1. GOTCHA: SqlException 2601/2627 nietestowalne
  jednostkowo (brak publicznego ctora) — „ten sam webhook 2×" pokryte ścieżką WebhookExists; format switch/case przez `dotnet format`.

**FAZA F KOMPLETNA** (F1+F2+F3).

**FAZA E ZROBIONA** (commit `efa76da`, 110 plików, zachowanie 1:1): reorg folder↔namespace. `Helpers/` USUNIĘTY —
zawartość rozeszła się: `Common/Helpers/` (Email/SqlHelper/NipValidator/Articles+`Common.Helpers.Articles`),
`Audit/` (Logger: IProjectLogger/ProjectLogger/LogScrubbing → `TachoPingBE.Audit`), `Auth/` (TokenService+PasswordHasher:
ISessionService/ITokenHasher/IPasswordHasher → `TachoPingBE.Auth`). ~50 konsumentów (using) — mechaniczną część
zrobiły agenty Haiku ([[feedback_haiku_for_simple_renames]]). GOTCHA: przenosząc typ z `Common.Helpers` do namespace
POZA Common (Auth/Audit) tracisz widoczność typów-przodków z `Common` (np. `BaseRepository` w `TachoPingBE.Common`)
→ trzeba dodać `using TachoPingBE.Common;`. Email-tree merge (Helpers/Email ↔ Notifications/Email) NIE zrobiony (poza
zakresem E-full). 148/148, Release 0/0.

**ZNANE (do decyzji):** security-scan złapał TLS-validation w `Common/Helpers/Email/SmtpClientWrapper.cs` (pre-existing,
tylko przeniesiony w E): `chain.ChainStatus.All(...)` na pustej kolekcji = vacuous true → może zaakceptować NameMismatch.
Fix odłożony (nie mieszać z 1:1 refaktorem E) — osobny commit bezpieczeństwa lub osobne zgłoszenie.

**D2b ZROBIONE** (BE branch `feature/1064-faza0-fundament-be` + FE branch `feature/1064-d2b-owner-restful-fe`):
`OwnerController` (537 lin.) → 4 zasobowe kontrolery (OwnerDashboard/Billing/Profile/FleetController) z trasami RESTful
+ id z body→route-param (usunięto 6 pustych DTO + 6 walidatorów, id z 4 DTO/walidatorów). FE: 3 serwisy
(owner/invoices/event-log) przepięte na nowe trasy; komponenty bez zmian (wołają metody serwisów, żaden nie robi
surowego URL). BE 148/148, Release 0/0. **Zweryfikowane Playwrightem** na żywym FE+BE (test.user2): dashboard/
billing/data/billing/invoices/profile/event-log → 200, fleet/cars/{id}/tacho-read → POST 204 (najtrudniejsza:
id-w-URL+CompanyGuid+body), 0 błędów konsoli. **WYMAGA wspólnego deployu FE+BE** (stara para przestaje działać).
Do zrobienia przez usera: `npm run lint:fix && format && build` na FE branchu (finishing) + merge obu branchy razem.

**WSZYSTKIE 5 odłożonych punktów PBI #1064 zamknięte** (D2a/D2b + E + F1/F2/F3 + wcześniejsze).

**TLS-fix ZROBIONY** (commit `be03954`, BE branch): hardening `SmtpClientWrapper.ServerCertificateValidationCallback`
(NameMismatch/NotAvailable→odrzuć; wymagany niepusty ChainStatus; toleruj tylko offline-revocation). Release 0/0.
Uwaga env: `dotnet test` nie zbuduje się gdy BE działa (`dotnet run` blokuje TachoPingBE.exe) — to blokada pliku, nie regresja.

**Faza 4 (vertical slice → `Features/`) — PLAN ODŚWIEŻONY 2026-07-01, NIEROZPOCZĘTA.** Plan:
`C:\Users\Damian\.claude\plans\mam-wszystkie-kontrolery-repozytoria-hidden-wren.md`. To OSTATNIA
pozostała faza strukturalna (dissolucja `Controllers/Repositories/DTO/Models` — wciąż płaskie:
349/129/30 plików; brak `Features/`). Wszystkie wcześniejsze fazy (0–3/A–F) zamknięte, więc bramka
wejścia spełniona. Decyzje usera: **pełny slice** + **NOWY PBI (nie #1064), Sprint 2**. Odświeżono
7 nieaktualnych przesłanek: SqlHelper już w `Common/Helpers/SqlHelper/` (rozjazd naprawiony w E);
jedyny pozostały rozjazd = `BaseRepository.cs` w root (namespace `TachoPingBE.Common`); Owner =
4 kontrolery CQRS (nie „łamie CQRS"); orkiestratory zdekomponowane+testy (`Notifications/Dispatch/`,
`Commands/Payments/ProcessStripeWebhook/{Events,Shared}/`); Email tree do scalenia teraz z
`Common/Helpers/Email/` (+ samotny `Notifications/Email/EmailDigestSender.cs`). Rdzeń planu
(zasada `namespace==folder`, przepis per-funkcja, kolejność ryzyka) BEZ zmian.
