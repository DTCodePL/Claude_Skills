---
name: figma-timeout-nie-znaczy-brak-zmian
description: "Timeout use_figma to nie to samo co blad — skrypt potrafi wykonac sie w calosci, wiec przed ponowieniem trzeba sprawdzic stan"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6e059ada-4e5c-4c27-b87e-a14810ae778f
  modified: 2026-08-10T19:30:20.652Z
---

`use_figma` gwarantuje atomowość **przy błędzie** — skrypt, który rzucił wyjątek, nie zmienia
pliku. **Timeout nie daje tej gwarancji.** 2026-08-10 skrypt budujący lupę zwrócił
„The operation timed out", a przy sprawdzeniu okazało się, że **wykonał się w całości**:
awatar przewiązany, oczko przemianowane i przeskalowane, trzy węzły klucza skasowane,
rączka sklonowana.

**Why:** ponowne uruchomienie tego samego skryptu dołożyłoby **drugą** rączkę, a potem
rzuciło błędem na `trzon.clone()` — bo `Klucz trzon` już nie istniał. Diagnoza poszłaby
w stronę „skrypt jest zły", a zły był tylko brak weryfikacji.

**How to apply:** po timeoucie **nigdy nie ponawiaj zapisu na ślepo**. Najpierw skrypt
read-only, który wypisuje dzieci dotkniętych węzłów (nazwy, rozmiary, wiązania), i dopiero
z tego decyduj: kontynuować, poprawić czy cofnąć. Pisz skrypty tak, by dały się bezpiecznie
powtórzyć — szukaj węzła przed klonowaniem i rzucaj czytelnym błędem, gdy go brak.

Powiązane: [[figma-render-nie-jest-dowodem]], [[figma-green-audit-false-positives]]
