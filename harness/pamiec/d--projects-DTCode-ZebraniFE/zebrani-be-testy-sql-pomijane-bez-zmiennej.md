---
name: zebrani-be-testy-sql-pomijane-bez-zmiennej
description: "Testy integracyjne ZebraniBE ([SqlServerFact]) są POMIJANE bez ZEBRANI_TEST_SQLSERVER — zielony dotnet test nie dowodzi ścieżek bazodanowych"
metadata:
  node_type: memory
  type: project
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-28T12:50:15.156Z
---

`ZebraniBE.Tests` — testy `[SqlServerFact]` / `[SqlServerTheory]` (fixture efemerycznej bazy) są **pomijane**, gdy zmienna `ZEBRANI_TEST_SQLSERVER` nie jest ustawiona (`ZebraniBE.Tests/Common/Persistence/SqlServerTestEnvironment.cs`). Stan 2026-09-28: zmienna nie jest ustawiona w żadnym zakresie (proces/User/Machine), więc zwykłe `dotnet test` przechodzi „na zielono” bez ani jednego testu na bazie — liczba „pominięto” w podsumowaniu to sygnał.

Wartość lokalna (serwer, BEZ `Initial Catalog` — fixture dokleja własną bazę): `$env:ZEBRANI_TEST_SQLSERVER='Server=.\SQLEXPRESS;Integrated Security=true;TrustServerCertificate=true'` — tylko na czas procesu.

**Why:** odkryte przez wykonawcę etapu 7 (PBI #1762); walidacje BE wcześniejszych etapów Feature 1755 mogły przejść bez testów bazodanowych.

**How to apply:** każdy brief BE i każda walidacja BE u architekta ustawia zmienną w tym samym poleceniu co `dotnet test` i podaje w raporcie liczbę pominiętych (oczekiwane ~0). Zob. [[dotnet-zablokowany-debug-buduj-release]].
