---
name: sprzatanie-pamieci-2026-12-20
description: "Jednorazowe sprzątanie pamięci z akceptacją właściciela (2026-12-20, 335 → 316 notatek); Auto Dream niewłączony; kopia zip sprzed zmian"
metadata:
  node_type: memory
  type: project
  originSessionId: e23c833e-b730-4614-80ea-5a134835a7e0
  modified: 2026-12-20T17:49:05.425Z
---

2026-12-20 właściciel wybrał **jednorazowe sprzątanie z akceptacją** zamiast automatycznego Auto Dream (kolega polecał „Dreaming”). Claude Code 2.1.353 ma w kodzie ustawienie `autoDreamEnabled`, ale panel `/memory` w VS Code nie pokazuje przełącznika. Wpisu w `settings.json` nie dodano.

Przebieg:
- przegląd 3 × Spark `max`, po jednym na pakiet indeksów, wobec kopii aktualnych reguł;
- jedna lista do akceptacji, 75 zmian;
- edycje 2 × `wykonawca`;
- usunięcia, indeksy i odnośniki skryptem architekta.

Wynik: 13 notatek usuniętych, 6 scalonych, ok. 55 poprawionych albo skróconych. Jawny klucz AA usunięty z notatek. Notatka `proba-fal-rownoleglych-dane` została, bo jej danych nie ma w archiwum routingu.

Kopia sprzed zmian: `memory-kopia-2026-12-20.zip` obok folderu `memory` (zawiera dawny klucz AA, nie wysyłaj jej nigdzie).

**Why:** w propozycjach przeglądu ok. 5 z 82 twierdzeń było błędnych albo nieścisłych. Raz błędna była też korekta architekta: zdanie „most often broken by copying a neighbouring file” jest w `AGENTS.md` FE, tylko w innej sekcji niż sprawdzana.

**How to apply:** przy kolejnym sprzątaniu powtórz schemat: kopia → przegląd → lista do akceptacji → edycje → kontrola struktury. Każde twierdzenie „nie ma w regułach” sprawdzaj grepem całego pliku, nie jednej sekcji. Auto Dream włączaj dopiero za zgodą właściciela, po kopii folderu.
