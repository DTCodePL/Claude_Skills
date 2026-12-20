---
name: qas-skrypty-sql-nie-ruszaja-seedow
description: Skrypty SQL w przypadkach QA Sphere nie zmieniają stanu programów z seedów — stan „zakończony” daje własny syntetyczny program; recenzja tego nie łapie
metadata:
  node_type: memory
  type: feedback
  originSessionId: 607dbce4-70fc-424d-8b96-b08d570d25f9
  modified: 2026-10-23T01:35:34.989Z
---

Przypadek QA Sphere, który potrzebuje karty programu zakończonego (albo innego stanu niedostępnego w UI), **zakłada własny syntetyczny program** skryptem i sam go sprząta. **Nigdy nie przestawia statusu, `ClosedAt` ani `DataRetentionUntil` programu z seedów.**

Wzór: blok „Bar Zamknięty” w `Script950004 - seed-demo-customer-cards.sql` (status 3, `ClosedAt`, `ProgramClosureReasonId`, `DataRetentionUntil = ClosedAt + 30 dni`, wiersz `StampProgramSettings`). Do tego zabezpieczenie `THROW`, gdy program już istnieje. Sprzątanie w transakcji po nazwie programu i nazwisku-znaczniku sprzedawcy.

**Why:** PBI #1806 (2026-10-23). Generator (Gemini) kazał właścicielowi dodać sprzedawcę do „Stara Piekarnia” onboarding-kopia2, zamknąć ją skryptem, a „przywrócić” na `ACTIVE`. Tymczasem w seedzie jest ona celowo `CLOSED`, bo test kopiowania programów w kreatorze tego wymaga (`Script950002`, nagłówek). Dwa inne błędy tego samego przebiegu:
- 6 rekordów z tym samym numerem i PIN-em łamało `UQ_StaffAssignments_Phone_Pin`;
- sprzątanie zostawiało sprzedawcę na liście właściciela.

Recenzent Sol `high` zgłosił inne braki SQL (`TOP 1`, `LastLoginAt`), ale tych trzech nie zauważył. Znalazł je architekt, czytając wszystkie skrypty zapisujące przed drugą recenzją.

**How to apply:**
- Przed recenzją i bramą podglądu wypisz wszystkie `UPDATE`/`DELETE`/`INSERT` z pliku podglądu i sprawdź je wobec seedów (`Script9500*`) i indeksów unikalnych (`sys.indexes` z `filter_definition`).
- W briefie generatora podaj wzór syntetycznego programu z góry.
- „Bar Zamknięty” z seeda nie nadaje się jako stały cel: ma `DataRetentionUntil` z chwili seeda, więc na PRE mógł już przejść cykl retencji.

Powiązane: [[qasphere-testy-zebrani]], [[qas-context-bez-tresci-przypadkow]].
