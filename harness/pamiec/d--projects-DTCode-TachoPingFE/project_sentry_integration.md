---
name: project_sentry_integration
description: "Sentry.io integracja BE — error tracking przez ProjectLogger, correlationId triangle FE↔DB↔Sentry, pending real auth token/org/project"
metadata: 
  node_type: memory
  type: project
  originSessionId: 1d74a93c-d2fd-4c01-a789-caa2285bbc19
---

Sentry zintegrowany w TachoPingBE (pakiet `Sentry.AspNetCore` 6.6.0, `webBuilder.UseSentry()` w Program.cs).

**Architektura — jeden lejek:** `ProjectLogger.Log()` wysyła równolegle do konsoli + tabeli `[Logs]` + Sentry (`SentrySdk.CaptureException`). Wszystko dzieli JEDEN `correlationId` (Guid): tag w Sentry, kolumna `CorrelationId` w DB, oraz `ProblemDetails.Extensions["correlationId"]` zwracany na FE dla 5xx (GlobalExceptionHandler). Triangle: błąd u usera → szukaj po correlationId w DB i w Sentry. GlobalExceptionHandler dokłada `AdditionalInformation = "METHOD /ścieżka?query"`.

**Czemu Sentry, a nie tylko DB:** insert do `[Logs]` jest w try/catch który połyka błąd do konsoli — gdy przyczyną 500 jest transient SQL/połączenie, log do DB też pada i znika (realny przypadek: 500 na confirm-car-tacho-read nie zalogowało się). Sentry jest niezależny od naszej bazy, więc łapie zdarzenie mimo to.

**Config:** sekcja `Sentry` w appsettings (Dsn + SendDefaultPii=false + MinimumEventLevel=Error). Dev: `appsettings.Development.json` ma `Dsn=""` → SDK wyłączony lokalnie (Debug=true gdyby włączyć). DSN prod już wpisany (o4511551838945280 / projekt 4511551841239120, region .de).

**Rozdział środowisk prod vs preprod (czerwiec 2026):** oba kontenery startują z `ASPNETCORE_ENVIRONMENT=Production`, a Sentry bez jawnego `Environment` brał właśnie tę wartość → prod i preprod lądowały jako JEDNO environment „production" w Sentry. Fix w `deploy-mikrus.yml`: dorzucone `-e "Sentry__Environment=${{ inputs.environment == 'Prod' && 'production' || 'preprod' }}"` (przy `Sentry__Dsn`). Działa od następnego deployu OBU środowisk; stare zdarzenia nie przepisują się wstecz. FE nie ma Sentry (tylko BE).

**Capture jest JAWNY w loggerze** (nie auto-middleware Sentry): bo GlobalExceptionHandler obsługuje wyjątek (`UseExceptionHandler` zwraca true), więc nie dochodzi do middleware Sentry — brak duplikatów.

**Source upload skonfigurowany (w `.csproj`):** `SentryOrg=ddsoftware`, `SentryProject=tachoping`, `<SentryAuthToken>` = realny token `sntryu_…` (Damian wkleił na sztywno — UWAGA: sekret jest w gicie; env var `SENTRY_AUTH_TOKEN` ma pierwszeństwo gdyby chcieć go wyjąć). Upload symboli/źródeł odpala się automatycznie tylko przy buildzie Release (warunek Org+Project+Release). Org ID=4511551838945280, Project ID=4511551841239120, region EU.

**Application Metrics (czerwiec 2026):** włączone trace-connected metrics SDK. GOTCHA wersji: stare metrics API (`SentrySdk.Metrics.Increment/Gauge/Timing/Set` + `ExperimentalMetrics`) USUNIĘTE w SDK 5.0.0 (Sentry odrzuca od 7 paź 2024) — NIE używać; nowe stabilne od 6.3.0: `options.EnableMetrics` + `SentrySdk.Metrics.EmitCounter/EmitGauge/EmitDistribution(name, value, [KeyValuePair<string,object>...])`. Wdrożenie REUŻYWA event logu: jeden cienki wrapper `IAppMetrics`/`SentryAppMetrics` (singleton, Common/Helpers/Metrics/, no-throw) emituje z chokepointu `AuditLogger.EmitAsync` licznik `audit.event` z tagami `code`/`event_class`/`channel`/`actor` (niska kardynalność, bez PII) — PRZED filtrem `IsPerUser` (liczymy też globalne: maile/SYS/joby). `options.EnableMetrics=true` jawnie w Program.cs. Lokalnie DSN="" → emisja no-op; weryfikacja TYLKO na środowisku z DSN (Explore→Metrics, metryka `audit.event`). Build net10 czysty (0 błędów). Niezacommitowane.

FE dostaje `correlationId` w body błędu automatycznie; opcjonalny follow-up to pokazanie go w toaście 5xx (nie zrobione). Powiązane: [[project_cqrs_crosscutting]] (FE czyta err.status + err.error.code).
