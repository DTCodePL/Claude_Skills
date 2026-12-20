---
name: primeng-inputicon-bez-styleclass
description: "PrimeNG 22 `p-inputicon` nie ma wejścia `styleClass` — ikona przez projekcję `<i class=\"pi pi-x\">`; `<legend>` nie jest elementem flex"
metadata: 
  node_type: memory
  type: project
  originSessionId: 05c26404-402d-44f8-9005-e62ad816bc54
  modified: 2026-09-15T22:35:03.664Z
---

Dwie ciche pułapki z kart Sprzedawców (Feature #1493, 2026-09-16), obie bez błędu kompilacji
ani lintu — wychodzą wyłącznie na zrzucie z przeglądarki:

1. **`<p-inputicon styleClass="pi pi-search" />` renderuje PUSTY element.** W PrimeNG 22.1
   `InputIcon` ma tylko `hostName` i `<ng-content>`; ikonę wkłada się do środka:
   `<p-inputicon><i class="pi pi-search" aria-hidden="true"></i></p-inputicon>`. Trzy pola
   (wyszukiwarka, imię, nazwisko) były bez ikon, testy zielone.
2. **`<legend>` nie uczestniczy w układzie flex/grid `<fieldset>`** (specjalne pudełko
   legendy) — przycisk „Zaznacz wszystkie" spadał do nowej linii mimo `justify-content:
   space-between`. Rozwiązanie: legenda `zeb-visually-hidden` niesie dostępną nazwę grupy,
   a widoczny wiersz nagłówka to `div` z kopią tekstu (`aria-hidden`) i przyciskiem.

**How to apply:** po każdym „gotowe" subagenta na komponencie z ikonami w polach albo
`fieldset` — zrzut z przeglądarki, nie snapshot a11y (oba defekty są niewidoczne w drzewie
dostępności).

Pokrewne: [[ng-serve-hmr-stary-styl-w-browser-check]], [[signal-forms-invalid-maluje-primeng-od-razu]]
