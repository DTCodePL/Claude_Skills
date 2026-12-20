---
name: mplrt-testy-be-lokalny-sql
description: "Testy integracyjne MPLRT BE lokalnie na SQL Server Express (Windows), bo MPLRT_TEST_SQLSERVER nie jest ustawiona w środowisku"
metadata:
  node_type: memory
  type: reference
  originSessionId: 8cb88516-b621-4c29-aff3-2e552f6859c9
  modified: 2026-12-12T12:44:54.471Z
---

Zmienna `MPLRT_TEST_SQLSERVER` nie jest ustawiona na stałe (ani w procesie, ani w User/Machine), więc bez niej `SqlServerTheoryAttribute` po cichu pomija testy integracyjne (wynik „pominięto”). Lokalnie działa usługa Windows `MSSQL$SQLEXPRESS`; fixture sam zakłada bazy, więc wystarczy:

`$env:MPLRT_TEST_SQLSERVER = 'Data Source=localhost\SQLEXPRESS;Integrated Security=True;TrustServerCertificate=True'`

przed `dotnet test` albo `fala-odbior --pelny` (sprawdzone 2026-12-12, GetSponsorLogoApiTests 8/8). CI ma własny efemeryczny kontener mssql.

**How to apply:** w briefie BE nie pisz, że zmienna „jest ustawiona” — podaj wykonawcy powyższą linię. Wynik testów z „pominięto” > 0 to brak bazy, nie zieleń.
