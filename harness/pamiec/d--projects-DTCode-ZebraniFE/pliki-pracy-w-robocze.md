---
name: pliki-pracy-w-robocze
description: "Pliki pracy poza scratchpadem tylko w D:\\projects\\DTCode\\_robocze\\<nr>-<rodzaj>\\, nigdy nowy folder w korzeniu DTCode; sprzątanie przy domknięciu + hook 14 dni"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 951a5c23-fe71-4bca-b9d5-4ee7c868a7a9
  modified: 2026-10-19T13:20:30.391Z
---

Pliki pośrednie zadania domyślnie trzymaj w scratchpadzie sesji. Do `D:\projects\DTCode\_robocze\<numer>-<rodzaj>\`
(np. `2715-qasphere`, `2715-recenzja`) idzie tylko to, co worker ma otworzyć sam (`agy` czyta wyłącznie
`D:\projects\DTCode`), i to, co musi przeżyć sesję. **Nigdy nowy folder w korzeniu `D:\projects\DTCode`.**
Po odbiorze zadania usuń `_robocze\<numer>-*`; przerwane sprząta hook SessionStart
`~/.claude/bin/sprzatanie-robocze.mjs` po 14 dniach bez zmian (plik `.zachowaj` w korzeniu folderu go wyłącza,
dziennik `~/.claude/limity/sprzatanie-robocze.jsonl`). Narzędzia wielokrotnego użytku (nie pliki zadania) leżą
w `D:\projects\DTCode\_narzedzia\` — hook ich nie dotyka (np. `stripe-e2e-zebrani`, [[zebrani-stripe-konto-testowe]]).

**Why:** 2026-10-19 Damian: „zrobił się straszny śmietnik… masa zbędnych folderów, które nie są usuwane po pracy”.
32 foldery (`_qasphere-*`, `_review-*`, `_weryfikacja-*`, `_pbi2290` z 1,15 GB kopią BE, `.zebrani-work`) — skill
QA Sphere kazał je zakładać bez kroku usunięcia, a workerzy nie mogą sprzątać (`dtcode-guard` blokuje `rm -r`).
Przy sprzątaniu przepadł doraźny `verify_normalized.py` — zanim usuniesz katalog, sprawdź, czy nie ma w nim
narzędzia, którego nie ma nigdzie indziej (wtedy przenieś do `_narzedzia` albo do `Claude_Skills`).

**How to apply:** reguła jest w skillach `qasphere-test-generator` v1.10 (Krok 7), `implement-ado-feature-zebrani`
v5.29 (sekcja „Pliki pracy”, Faza 6 pkt 9) i `external-workers` („Gdzie kłaść pliki dla workera”). Powiązane:
[[qas-verify-falszywe-roznice-po-bloku-kodu]].
