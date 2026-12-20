---
name: be-testy-integracyjne-lokalny-sqlexpress
description: "Testy integracyjne BE (ZebraniBE.Tests) działają lokalnie na SQLEXPRESS po ustawieniu ZEBRANI_TEST_SQLSERVER — nie raportuj ich jako „niemożliwych do uruchomienia\""
metadata:
  node_type: memory
  type: feedback
  originSessionId: 24f8c009-dbe4-4246-bd48-9c2e98e3e102
  modified: 2026-10-20T20:52:20.689Z
---

Na maszynie jest zainstalowany SQL Server (usługa `MSSQL$SQLEXPRESS`). Przed `dotnet test` w ZebraniBE ustaw
`ZEBRANI_TEST_SQLSERVER='Server=localhost\SQLEXPRESS;Integrated Security=true;TrustServerCertificate=true'`
(poziom serwera, bez Initial Catalog — fixture tworzy jednorazowe bazy). Bez zmiennej ~950 testów jest pomijanych,
a `BillingApiTests` pada z „brak bazy testowej". Pełny pakiet (2026-12-14): ok. 14 840 testów, ok. 6,5 min lokalnie (wcześniej ~22 min). Kolejność: `ZEBRANI_TEST_ORDER=reverse|random` + `ZEBRANI_TEST_ORDER_SEED` — porażkę z CI odtwarzasz ziarnem z jego `run_number`.

**Why:** użytkownik poprawił mnie (PBI #2774), gdy uznałem te testy za nieosiągalne lokalnie.
**How to apply:** walidację BE po fali uruchamiaj z tą zmienną; wykonawcom BE też podaj ją w briefie. Powiązane: [[workerzy-indeks]].
