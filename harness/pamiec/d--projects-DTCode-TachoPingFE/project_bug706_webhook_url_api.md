---
name: bug706-webhook-url-api
description: Bug
metadata: 
  node_type: memory
  type: project
  originSessionId: a7d89ba5-f0d7-450e-8290-407519d6a9d0
---

Bug #706 (HOLE-4, preprod): P24 wołał `urlStatus = {StatusUrlBase}/payments/p24/webhook`, a `StatusUrlBase` był bez `/api`. BE nie ma `UsePathBase` (kontrolery pod rootem), a do BE dociera się przez prefiks `/api` (SSR express w `server.ts` proxuje `/api/*` → BE, zdejmując `/api`). Webhook bez `/api` trafiał w catch-all Angulara → 200+index.html → P24 widzi 200, nie ponawia → płatności domykał tylko patrol rekoncyliacji (źródło #696 — gubienie instrumentu BLIK). Sonda autora #706: `POST .../api/payments/p24/webhook` → wiersz w PaymentWebhooks (id 12); bez `/api` → index.html.

Zaimplementowane (zatwierdzony plan A+B+C+D, pełne utwardzenie):
- **A (rdzeń):** `appsettings.json` domyślny `StatusUrlBase` → `https://tachoping.pl/api`. WŁAŚCIWA naprawa = zmienna GitHub Environments **`P24_STATUS_URL_BASE`** (repo `DTCodePL/TachoPingBE`, `deploy-mikrus.yml:105`). **USTAWIONE przez gh CLI 2026-06-18:** PreProd `https://pre.tachoping.pl/api`, Prod `https://tachoping.pl/api` (były bez `/api` — żywy dowód buga). Działa DOPIERO po REDEPLOY (workflow „Deploy (BE) to mikr.us", workflow_dispatch, wstrzykuje var do `docker run -e Przelewy24__StatusUrlBase`).
- **B (obserwowalność):** `PaymentWebhooks.ProcessedAt`+`Outcome` (Script00049, idempotentny); handler `ProcessP24WebhookCommandHandler` loguje na wejściu + `MarkWebhookProcessedAsync(outcome)` w KAŻDEJ gałęzi (stałe w `Payments/PaymentWebhookOutcomes.cs`). `server.ts`: 404 dla `/payments/*` (anty-maskowanie SPA-200).
- **C (odporność):** circuit breaker na kliencie P24 (`Przelewy24Configuration`, `AddResilienceHandler`+`AddCircuitBreaker`, BEZ retry — idempotencja register/charge; predykat łapie też `TaskCanceledException{InnerException:TimeoutException}` z HttpClient.Timeout 15s). `Reconciliation:MinAgeSeconds` 30→90.
- **D (504≠500):** `server.ts` timeout proxy 10s→20s (>15s klient P24 — to TEN proxy dawał 504, nie zewn. nginx). `server-error.interceptor.ts`: 502/503/504 NIE redirectują na `/public/500` (przepuszczane). `buy-form.ts`: gałąź 0/502/504 → toast `PUBLIC.BUY.ERROR_GATEWAY_UNAVAILABLE`. i18n: dodano ERROR_GATEWAY_UNAVAILABLE ×4 + uzupełniono BRAKUJĄCE `ERROR_PAYMENTS_UNAVAILABLE` w pl/uk/ru (były tylko w en; teraz reachable po zmianie interceptora).

Stan (2026-06-18): ZAKOŃCZONE od strony dev. Commity: BE `551a82f` (user zacommitował przez GitKraken — wciągnął też `Program.cs`/`Startup.cs` reorder migracji DbUp przed Hangfire z [[project_recurring_billing_hangfire]], sensowne, build OK), FE `1d54695` (dokładnie 7 plików). Oba na `origin/main`, wypchnięte.
Deploy: BE+FE × PreProd+Prod — wszystkie 4 workflowy zielone (gh workflow run deploy-mikrus.yml / deploy.yml -f environment=…). Sonda na żywo (OBA środowiska): `POST /payments/p24/webhook` → **404** (było 200+index.html), `POST /api/payments/p24/webhook` → **400 BadSignature ProblemDetails** (dociera do API). #706 NAPRAWIONY i zweryfikowany.
ADO: #707 Fix→Done, #706→Ready for tests (przypisany Piotr Tuński) + komentarz z dowodami. #708 Retest (Piotr) = finalna brama: realny zakup BLIK na PreProd → PAY-02 (webhook) nie PAY-07 (polling) + instrument BLIK (zamyka też [[project_bug696_blik_panel_instrument]]).
GOTCHA: stray `*_qodana.sarif.json` (untracked w BE) NIE jest mój — zostawiony.
