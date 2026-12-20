---
name: figma-ukrycie-dziecka-slotu-usuwa-wezel
description: "visible=false na dziecku auto-layoutu HUG w treści slotu instancji, pełnym zagnieżdżonych instancji bibliotecznych, po cichu USUWA węzeł zamiast go ukryć"
metadata:
  node_type: memory
  type: reference
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-26T17:56:11.228Z
---

Zmierzone 2026-09-26 (Feature 1755, makieta `Logged/Settings`, blok „Godziny otwarcia”): ustawienie
`visible = false` na dziecku auto-layoutu HUG, które leży w treści slotu instancji i zawiera wiele
zagnieżdżonych instancji bibliotecznych (7 wierszy dni z `Dropdown` i `Checkbox`), **nie ukrywa węzła —
w kolejnym wywołaniu `use_figma` węzła nie ma już w `children`**. Skrypt nie zgłasza błędu.

**Why:** zachowanie niezgodne z intuicją i ciche — audyt oparty na „ukryłem, więc jest” przepuszcza brak
treści w ramce, a przełączenie widoczności z powrotem nie ma czego pokazać.

**How to apply:** gdy stan „wyłączony” ma pokazać brak listy, usuń węzeł fizycznie (odpowiada to `@if`
w Angularze), zamiast ukrywać. Po każdej zmianie widoczności w treści slotu odczytaj `children`
w NOWYM wywołaniu i sprawdź, że węzeł istnieje. Pokrewne: [[figma-widocznosc-propaguje-sie-miedzy-wariantami]],
[[figma-hidden-frames-dont-reflow]], [[figma-layoutsizing-klamie-na-ukrytych-wezlach]].
