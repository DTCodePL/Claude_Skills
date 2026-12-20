---
name: figma-clone-ekranu-laduje-na-stronie-nie-w-sekcji
description: "clone() ekranu leżącego w SECTION odkłada kopię na stronę; x/y stają się bezwzględne, zrzuty izolowane tego nie pokazują"
metadata: 
  node_type: memory
  type: project
  originSessionId: 211c79fa-fdf6-4589-baa1-8ce22723d46f
  modified: 2026-09-21T09:37:36.700Z
---

`node.clone()` na ekranie będącym dzieckiem `SECTION` **nie dziedziczy rodzica** — klon ląduje jako dziecko strony. Ustawione po klonowaniu `x`/`y` są wtedy współrzędnymi kanwy, nie sekcji, więc ekran „mobile dark” fizycznie wisi w obrębie sekcji „desktop light”. Zmierzone 2026-09-21 przy PBI #2195 (8 klonów ekranów „karta rozwinięta” w sekcjach `716:3803` / `757:24648` / `765:5969` / `781:6189`).

**Why:** `get_screenshot` renderuje węzeł izolowanie, więc 12 zrzutów wyglądało poprawnie; wyszło dopiero przy liczeniu `max(child.y + child.height)` po dzieciach sekcji — brakowało nowych ekranów, a wysokość sekcji liczyła się od starych.

**How to apply:** po `clone()` zawsze `section.appendChild(clone)` **przed** ustawieniem `x`/`y`, a w odczycie kontrolnym wypisz `clone.parent.id` i porównaj z rodzicem źródła. Weryfikuj układ zrzutem **całej sekcji**, nie pojedynczych ekranów. Powiązane: [[figma-rozszerzenie-zestawu-przez-appendchild]] (ta sama rodzina: `clone()` odkłada kopię na stronę, nie do zestawu), [[figma-render-nie-jest-dowodem]], [[figma-odcisk-musi-testowac-kolizje]].
