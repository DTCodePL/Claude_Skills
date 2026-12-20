---
name: project_pbi1078_vertical_slice_execution
description: Wykonanie vertical slice BE do Features/ (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: a612d185-cb00-49da-a910-3403b2ac4bb0
---

Wykonanie **Fazy 6 / PBI #1078** „Reorganizacja BE do vertical slice (Features/)" — ostatnia faza
retrofitu architektury BE. Branch: `feature/1064-faza0-fundament-be` (BE repo; dorzucamy tu, nie nowy
branch — decyzja usera). Plan: `mam-wszystkie-kontrolery-repozytoria-hidden-wren.md`. Powiązane:
[[project_pbi1064_be_architecture_execution]] (poprzednie fazy A–F, wszystkie zamknięte).

**ADO:** PBI **#1078** pod Feature #1061 „Poprawa architektury BE" (Epic #1059), Sprint 2. Taski
#1079 BE (kontakt) + #1080 Manual tests (Piotr). UWAGA: ADO „Faza 4"=#1071 to CO INNEGO (walidacja/
pipeline behaviors) — dlatego nazwane „Faza 6". Commity odwołują #1078.

**Decyzje usera:** (1) PEŁNY vertical slice; (2) każde repo → funkcja GŁÓWNEGO właściciela, aggregatory
cross-cutting (GDPR ExportAccountData, OwnerAuthResponseBuilder, dashboard) sięgają przez
`using TachoPingBE.Features.X`; (3) prefiks `Features/` dla WSZYSTKICH funkcji (też istniejące top-level
Audit/Auth/Payments/Notifications/Invoicing → do Features/ z re-namespace TachoPingBE.X→TachoPingBE.Features.X).

**Kluczowe odkrycie mapy (32-agentowy workflow):** warstwa danych jest MOCNO współdzielona — 17/28 repo
używa ≥2 funkcji (AuthorizationRepository=6, SubscriptionRepository=5). Czysty samowystarczalny slice
niemożliwy; stąd cross-feature usings. Ownership manifest (repo→funkcja) w scratchpadzie:
`...\scratchpad\slice-ownership-manifest.md` (odtwórz z mapy jeśli zniknie).

**SIEĆ BEZPIECZEŃSTWA (zacommitowana):**
- `499a058` fix: bump Microsoft.OpenApi 2.0.0→2.7.5 (CVE GHSA-v5pm-xwqc-g5wc / NU1903 wywalał restore).
- `d6a286a` chore: usunięto 7 osieroconych SQL VehicleDictionaryRepository (dead code po Script00018).
- `f211414` test: **SqlResourceIntegrityTests** — guard refleksyjny: każdy osadzony repo-SQL musi mieć
  typ pod {ns}.{ClassName} wyprowadzonym ze ścieżki zasobu. ŁAPIE rozjazd namespace↔folder w `dotnet test`
  (inaczej pada dopiero w runtime). To zastępuje smoke runtime. Baseline: build Release 0/0, testy 149/149.

**RECIPE per funkcja (zwalidowany na Consent `181918c`):**
1. Edytuj namespace w plikach funkcji: `TachoPingBE.{Controllers|Commands.X|Queries.X|Repositories|
   Repositories.Interfaces|Repositories.DAO.X|Repositories.Parameters.X|DTO.Requests.X|DTO.Responses.X}`
   → `TachoPingBE.Features.{F}[.{Commands|Queries}.X | .Dto.Requests|.Dto.Responses]`. GOTCHA: typy w
   namespace NADRZĘDNYM są widoczne bez `using` (child ns widzi parent) → same-feature sub-ns nie potrzebują using.
2. `git mv` plików do `Features/{F}/...`; repo+SQL `Sql/{Repo}/` PRZENIEŚ W PARZE (guard pilnuje).
3. `dotnet build ...slnx -c Release` → kompilator wskazuje cross-feature konsumentów (brakujące using).
4. Dodaj `using TachoPingBE.Features.{F};` u konsumentów; USUŃ using do znikłych namespace (CS0234).
5. build 0/0 + `dotnet test` 149/149 (guard). Commit `refactor(be): #1078 vertical slice {F} -> Features/{F}/`.

**Środowisko:** BE działa w Debug (bin\Debug) — buduj/testuj w `-c Release` (osobny output, brak locka).
Guard/testy w Release. LF→CRLF warning = norma (autocrlf), nie regresja.

**LEKCJE (z Config):**
- **Projekt TachoPingBE.Tests TEŻ konsumuje typy funkcji** — buduj `.slnx` (oba projekty); testy referują
  handlery/interfejsy/DTO funkcji. Fix usingów też w testach (np. `using TachoPingBE.Features.Config.Queries.GetX`).
- **Cascade-unmasking**: C# tłumi błędy w CIAŁACH metod dopóki są błędy deklaracji (ctor injection).
  Po naprawie pierwszej partii wychodzą kolejne (Planner/Reconciler/InvoiceIssuing przy GetRequiredService<T>
  w metodzie). ITERUJ build-fix, ALBO lepiej: z MAPY weź WSZYSTKICH konsumentów repo i dodaj usingi PRZED
  pierwszym buildem (grep `IXRepository` w main+tests). Mechaniczne dodanie usingu → agent Haiku ([[feedback_haiku_for_simple_renames]]).

**POSTĘP: KOMPLETNE ✅** — wszystkie 14 funkcji w `Features/` + Maintenance + sprzątanie. 18 commitów
na `feature/1064-faza0-fundament-be` (baseline be03954 → e112213), każdy build Release 0/0 + testy 149/149
(w tym guard SQL). Slice commity: Consent 181918c, Config 73cab3d, Cars 99f757b, Drivers 748897a,
Articles e0de908, Public 0a26aa1, Admin aa9092d, Owner aabca04, Subscriptions 81ac1fe, Invoicing d44c798,
Audit 48f14dd, Auth bb18bed, Notifications baad3f1, Payments 3f4b1ad, sprzątanie e112213.
**Efekt:** 839 plików w `Features/{14 funkcji}` + `Features/Maintenance`; `Controllers/Commands/Queries/
BackgroundServices/Repositories` PUSTE/usunięte; wspólne zostają: `Common/Persistence/Middleware/Models`
(encje), `DTO/Responses/{Common/PagedResult, Payments/BillingDataResponse}`, `Scripts/` (DbUp nietknięte).

**Metoda:** subagenci sonnet per funkcja (edytują+git mv, raportują) → ja build .slnx + testy + commit.
Istniejące top-level foldery (Audit/Auth/Payments/Notifications/Invoicing) = bulk sed `TachoPingBE.X`→
`TachoPingBE.Features.X` + fix częściowo-kwalifikowanych (`Audit.Enums.X`) + partial moves. GOTCHA subagentów:
mogą spawnować sub-agentów zamiast robić sami (dodaj „do it YOURSELF, no Agent tool"); długo działają, bywają
late-notifications i wyścigi (build to arbiter — zawsze weryfikuj sam).

**OPCJONALNE/ODŁOŻONE (kosmetyka, nie robione):** scalenie drzewa Email (Common/Helpers/Email +
Features/Notifications/Email); BaseRepository root→Persistence; 2 wspólne DTO (PagedResult/BillingDataResponse)
→ Common; encje Auth (UserEntity itd.) fizycznie w Models/ ale ns Features.Auth.Models (folder≠ns kosmetyczny).

**DO ZROBIENIA PRZEZ USERA:** (1) runtime smoke / task Manual tests #1080 (boot FE+BE, sprawdź login/checkout+
webhook/powiadomienia/faktury — guard+testy pokrywają ścieżki SQL, ale nie pełny runtime); (2) review + merge
brancha (18 commitów #1078 stackowane na niezmergowanym #1064 → merge razem). Kolejność (risk asc): Consent✓ → Audit → Public → Config →
Cars → Drivers → Articles → Admin → Owner → Auth → Invoicing → Subscriptions → Notifications → Payments.
Na końcu sprzątanie: scalenie Email tree (Common/Helpers/Email + Notifications/Email), BaseRepository
root→Persistence, DataRetention+Commands/Maintenance→Shared/Maintenance. Weryfikacja: puste
Controllers/Repositories/DTO/Models (poza świadomie wspólnym obszarem) + pełny build/test.
