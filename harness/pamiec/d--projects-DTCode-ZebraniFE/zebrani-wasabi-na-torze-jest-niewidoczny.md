---
name: zebrani-wasabi-na-torze-jest-niewidoczny
description: "Wasabi jako wypelnienie paska postepu na torze surfaces/band daje 1,3:1 w Light — do miernikow danych bierz Jade"
metadata:
  node_type: memory
  type: reference
---

Zmierzone 2026-08-20 przy mierniku „Programy 3 z 5" na `Logged/Admin/Users`:

| Wypełnienie | Tor `Semantic/surfaces/band` | Light | Dark |
| --- | --- | --- | --- |
| `Semantic/surfaces/primary` (= `utility/primary`, Wasabi `#b7e34b`) | `#f2efe9` / `#0c1c1c` | **1,30:1** | 13,04:1 |
| `Semantic/utility/secondary-background` (Jade `#2f6f68` / `#86c4bb`) | — | **5,09:1** | 8,87:1 |

Wasabi „wygląda" na widoczne, bo różni się odcieniem, ale luminancyjnie leży tuż obok jasnego toru — w Light wypada poniżej progu 3:1 dla elementu graficznego. Jade przechodzi w obu motywach z zapasem.

**Why:** odruch mówi „pasek postępu = kolor marki = primary". To ta sama pułapka co „Wasabi jest kolorem tła, nie tekstu", tylko przeniesiona na cienki element graficzny — a zrzut ekranu jej nie ujawnia.

**How to apply:** Wasabi zostaw wypełnieniom o dużej powierzchni z tekstem Ink (CTA, aktywna pozycja menu). Każdy cienki miernik, wskaźnik i obrys licz przed użyciem; domyślnie bierz Jade. Powiązane: [[skill-tokens-are-stale]], [[wcag-threshold-scope-before-patch]], [[zebrani-danger-text-nie-dziala-na-messages-error]].
