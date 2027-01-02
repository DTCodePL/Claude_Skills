---
name: dokumentacja-zrodlem-prawdy-nigdy-pomijana
description: "TWARDE (Damian 2026-09-30) — dokumentacja produktowa Zebrani to źródło prawdy; każda zmiana zachowania/napisu/reguły/decyzji aktualizuje ją w tym samym zadaniu, nigdy pomijana"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 23e454b7-ade8-4fc9-8725-3bbbdf7e1b26
  modified: 2026-10-12T17:29:00.887Z
---

Dokumentacja produktowa (`d:\projects\DTCode\Dokumentacja\Zebrani`) jest **źródłem prawdy (SoT)**. Kod, testy
i makiety idą za nią. Każde zadanie — także refaktor i Bug — ma w planie punkt „Dokumentacja”
(co się zmienia albo „bez zmian” z uzasadnieniem), zmiana idzie w tym samym zadaniu przed bramą (dokument
`zatwierdzony` — datowaną rewizją na końcu pliku, wzór „## Rewizja RRRR-MM-DD — …”, commit w repo `Dokumentacja`
z numerem PBI), a raport bramy ma punkt „Dokumentacja”. Zachowanie w kodzie, którego dokument nie opisuje albo
któremu przeczy — dopisać albo zgłosić właścicielowi, nigdy przemilczeć. Zadanie z nieaktualną dokumentacją nie
jest skończone.

**Why:** 2026-09-30, PBI #2617 — przypadki QA 1180–1182 testowały zachowanie edytora godzin (zakres zastępczy
08:00–18:00, „Zamknięte” czyści godziny), którego zatwierdzony `UI-KONTO-USTAWIENIA` nie opisywał; wyszło dopiero
na pytanie właściciela. Właściciel: „dokumentacja to source of truth… nigdy nie może być pomijana”.

**Rozszerzenie (Damian 2026-10-12):** dokumentację aktualizuj **na bieżąco** w trakcie implementacji, a po jej
zakończeniu rób **przegląd zgodności dokumentacji z tym, co faktycznie zaimplementowano** — w trakcie implementacji
coś się zmienia (obalona premisa, poprawka z recenzji, korekta na bramie). W skillu v5.23: dziennik rozbieżności
`~/.claude/worker-status/tasks/<numer>-dokumentacja.md`, sekcja raportu wykonawcy „Odchylenia od dokumentacji”,
Faza 4c (macierz zgodności w obie strony) przed bramą.

**Usterki znalezione obok zadania (2027-01-02, #4274):** porównaj każdą z dokumentacją, zanim nazwiesz ją Bugiem na
bramie. Z 13 zgłoszonych „starszych usterek” 5 okazało się opisanym zachowaniem, czyli zmianą zasady (PBI), i trzeba
było to prostować po zgodzie właściciela.

**How to apply:** reguła siedzi w `AGENTS.md`/`.claude/CLAUDE.md` obu repo (Project Coordinates, merge FE `6d6d4a7`,
BE `e5e4d59`) i w skillu `implement-ado-feature-zebrani` (od v5.7, mechanizmy z v5.23) — stosuj też poza skillem
(bugi, drobiazgi). Bugi idą przez `implement-ado-feature-zebrani` (`fix-devops-bug-zebrani` wycofany 2026-12-20): zgłoszenie sprzeczne
z dokumentem = zmiana wymagania i pytanie do właściciela; przegląd zgodności przed bramą.
Powiązane: [[zebrani-znacznik-rewizji-nie-zastepuje-tresci]], [[parafraza-pbi-nie-zastepuje-dokumentu]],
[[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]].
