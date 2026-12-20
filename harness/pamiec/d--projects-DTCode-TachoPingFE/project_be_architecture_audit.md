---
name: be-architecture-audit
description: "BE (TachoPingBE) conformance audit vs CLAUDE.md backend standard — verdict, decisions, plan location"
metadata: 
  node_type: memory
  type: project
  originSessionId: b0db065a-36c3-41f4-8b88-5be34fb2da8e
---

8-wymiarowy audyt (równoległe agenty czytające realny kod) backendu `d:\projects\DTCode\TachoPingBE` względem standardu BE w `CLAUDE.md` (ścisły CQRS: Controller→MediatR→Handler→Repository→.sql).

**Werdykt:** kod dojrzały, w większości zgodny — to projekt szlifu i egzekwowania, nie ratunek. Strong: data-access, security/multi-tenancy, integralność danych, warstwa serwisów (brak "drugiej architektury" — audyt dedykowany potwierdził zero sprawl). Weak: request-flow (kilka tłustych kontrolerów: OwnerController 11/24 akcji bez MediatR, SubscriptionController 5/6, ConfigController 3/3) i enforcement (ZERO .editorconfig/analizatorów/testów/CI-lint — standard żyje wyłącznie w dokumentacji).

Potwierdzone w kodzie (nie tylko audyt): luka scopingu `LoginByPinQueryHandler.cs:13` (pojazd po VehicleGuid bez kontroli CompanyGuid) oraz zdublowany `Script00020` (dwa różne skrypty, ten sam numer — NIE renamować, DbUp kluczuje po nazwie pliku, rename = re-run na prod).

**Decyzje podjęte (2026-06-30/07-01):**
1. Zakres porządków = PEŁNY RETROFIT TERAZ (class→record ~61 typów, .Sql→.sql 116 plików, foldery, var, scalenie Parameters/Params) — nie tylko nowy kod.
2. Egzekwowanie = ERROR OD RAZU (nie warning→error stopniowo), każda reguła naprawiana w 100% przed włączeniem.
3. Logowanie = ProjectLogger oficjalny standard (NIE wdrażamy Serilog mimo że CLAUDE.md go wymienia — do zaktualizowania w CLAUDE.md).
4. Luka LoginByPin = osobny bug w Azure DevOps (proces Bug+Fix/Retest), poza refaktorem architektury.

Konsekwencja decyzji 1+2: pełny retrofit + error-now bez siatki testów (zero testów w BE dziś) = realne ryzyko incydentu przy szerokich refaktorach mechanicznych. Stąd Faza 0 planu zawiera twardy warunek: `TachoPingBE.Tests` (xUnit) wąsko zakresowany na powierzchnie dotykane jako pierwsze (Owner/Subscription/Config/Stripe-webhook/LoginByPin) PRZED Fazą 1.

Plan zapisany: `C:\Users\Damian\.claude\plans\kontynuuj-delegated-stroustrup.md` (Faza 0 fundament → Faza 1 retrofit mechaniczny → Faza 2 tłuste kontrolery→CQRS → Faza 3 walidacja/pipeline → Faza 4 strukturalne).

Druga runda: SRP-violation hunt (6 klastrów: mega-files, kontrolery, handlery, repozytoria, serwisy/background, multi-type files) na żądanie usera ("mam wrażenie że łamiemy SRP w wielu miejscach"). Werdykt: intuicja PRAWDZIWA ale skoncentrowana — dług w ~13 dużych orkiestratorach (<2% bazy), nie rozsmarowany. 4 HIGH: `EmailNotificationService.cs` (1111 LOC, 10 typów maili×4 języki), `ProcessStripeWebhookCommandHandler.cs` (763 LOC, switch po 7 eventach Stripe), `OwnerController.cs` (861 LOC/24 akcje/9 zależności), `NotificationDispatcherService.cs` (401 LOC). `AuthorizationRepository.cs` (336 LOC/26 metod/5 osi) = rekomendowany PIERWSZY god-repo split (czyste przenoszenie, zero zmiany logiki). `ProcessStripeWebhookCommandHandler` i `NotificationDispatcherService` = jedyne pozycje z jawnym "NIE ruszać bez testów" (pieniądze+idempotencja, stan dostarczenia+budżety SMS).

Dodatkowo w tej samej sesji (bez nowych agentów, lekką ścieżką): potwierdzony rozjazd folder↔namespace — `Helpers/SqlHelper/SqlHelper.cs` fizycznie w `Helpers/`, namespace `TachoPingBE.Common.Helpers`; dwa drzewa Email (`Helpers/Email/` transakcyjne + `Notifications/Email/` digest) powinny się scalić pod `Notifications/Email/`.

SRP wpięty jako SOCZEWKA na istniejące fazy planu (nie osobny tor), poza Fazą 3 (NOWA) dedykowaną dekompozycji orkiestratorów wysokiego ryzyka. Pełny ranking i sekwencja w pliku planu.

Zob. [[feedback_subagent_cost_discipline]] — ta sesja użyła kilku dużych Workflow do audytu; kolejne pytania w tym wątku powinny iść lekką ścieżką.
