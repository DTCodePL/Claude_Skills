---
name: qas-offline-wymaga-zaladowanego-widoku
description: Ręczny przypadek QA z DevTools Offline musi najpierw otworzyć leniwie ładowany widok online — bez preloadingu nawigacja offline do niezaładowanego chunka się nie udaje
metadata:
  type: project
---

Zebrani FE nie ma strategii preloadingu: trasy `loadComponent` (np. `kody-qr`, `app.routes.ts`) pobierają chunk dopiero przy pierwszym wejściu. Przypadek QA „lista po błędzie sieci” (Bug #2550, ZEB2113), który włącza DevTools → Offline i dopiero potem nawiguje do widoku, testuje błąd ładowania chunka, a nie stan błędu listy — strona się w ogóle nie zamontuje.

**Why:** recenzja Gemini B podglądu QA dla Bugów #2686/#2550 (2026-11-03) wychwyciła to jako P1; potwierdzone brakiem `withPreloading` w konfiguracji routera.

**How to apply:** warunek wstępny takiego przypadku: otwórz widok docelowy online (chunk w pamięci karty), przejdź na inny widok w tej samej karcie, włącz Offline, wróć — bez przeładowania strony. To samo dotyczy briefów workera przeglądarki z przechwytywaniem sieci. Zobacz [[qasphere-indeks]].
