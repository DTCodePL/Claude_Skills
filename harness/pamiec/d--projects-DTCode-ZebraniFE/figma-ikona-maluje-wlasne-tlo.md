---
name: figma-ikona-maluje-wlasne-tlo
description: "Ustawienie fills na instancji ikony PrimeIcons daje pełny kwadrat tła, nie kolor glifu — koloruj VECTOR w środku"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: da44708b-fb7f-4603-91dc-63daefd50881
  modified: 2026-08-11T14:54:28.103Z
---

Ikony w pliku Zebrani to samodzielne komponenty z biblioteki, nazwane jak PrimeIcons bez przedrostka (`times`, `check`, `ban`, `user`, `phone`, `user-plus`). Instancja ikony to **ramka**, a glif siedzi w niej jako `GROUP > VECTOR`.

Ustawienie `instancja.fills = [paint]` maluje całą kwadratową ramkę instancji, a nie glif — efektem jest solidny prostokąt w kolorze, który miał być kolorem ikony.

**Why:** wygląda to identycznie jak znana pułapka „zamrożonego czarnego fallbacku", więc łatwo zdiagnozować to błędnie i zacząć naprawiać wiązanie zmiennej, które jest poprawne. Tu problem jest strukturalny, nie kolorystyczny.

**How to apply:** `instancja.fills = []`, a potem `for (const v of inst.findAll(n => n.type === 'VECTOR')) setBoundVariableForPaint(...)`. Sprawdź `vectors.length` w raporcie — ikony bywają wielowektorowe (`user` ma 2, `phone` 1, `user-plus` 4); pokolorowanie tylko pierwszego zostawia resztę w kolorze z biblioteki. Powiązane: [[figma-zamrozony-czarny-fallback]].

**Ukryty biały fill w komponencie `check`.** Sam komponent biblioteczny `check` (`641:21948`) niesie **niewidoczny** (`visible: false`), niezwiązany biały fill. Nie widać go na renderze, ale audyt „zero literałów" go znajdzie — i słusznie, bo wystarczy, że ktoś przełączy widoczność. Kasuj go na swoich instancjach; źródła w bibliotece nie ruszaj. Audyt paintów musi więc czytać także warstwy ukryte — [[figma-green-audit-false-positives]].

**Uzupełnienie 2026-08-20 — podmiana ikony w znaczniku zrywa jego kontrakt kolorystyczny.** `Tag` z biblioteki rodzi się z ikoną `ban`, której wektor jest związany z `Semantic/text/on-functional`. Po `swapComponent()` na inną ikonę wchodzą **wiązania nowego komponentu**, a wielościeżkowe PrimeIcons (`exclamation-triangle`, `times-circle`) mają wewnętrzne kontury związane z `Semantic/text/default-text` — czyli kolorem przeznaczonym na neutralną powierzchnię. Skutek: na wypełnionym znaczniku wykrzyknik i krzyżyk wychodzą **czarne zamiast białych** w Light i białe zamiast Ink w Dark. Jednościeżkowe ikony (`ban`, `envelope`) tego nie pokazują, więc wada wygląda losowo.

**How to apply:** po każdym `swapComponent()` ikony wewnątrz komponentu, który sam narzuca kolor treści (Tag, Button, Message), przejdź `findAll(VECTOR)` i zwiąż **wszystkie** wektory z tokenem tego komponentu. Sprawdzaj zrzutem w skali 8 — przy 100% różnica jest niewidoczna.
