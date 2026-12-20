---
name: ng-serve-hmr-stary-styl-w-browser-check
description: ng serve z HMR potrafi serwować stary styl komponentu w browser-check mimo przebudowy — do zrzutów dowodowych uruchamiaj --no-hmr
metadata:
  node_type: memory
  type: feedback
  originSessionId: ec6d0433-4dc6-4af9-a4be-ace849e04aa8
  modified: 2026-11-09T18:36:44.676Z
---

`ng serve` (domyślnie z HMR, SSR) po zmianie SCSS komponentu loguje „Page reload sent” / „Component update”, a świeża przeglądarka `browser-check` i tak dostaje **stary styl** (PBI #2905, 2026-11-09: usunięty prezent `::after` dalej był widoczny na zrzutach; po restarcie zniknął). Inne zmiany w tym samym przebiegu serwera przeszły poprawnie, więc błąd jest niedeterministyczny.

**Why:** zrzut „po poprawce” pokazywał defekt, który w źródle już nie istniał. Bez restartu odesłałbym błędną korektę albo uznał poprawną za nieskuteczną.

**How to apply:** serwer do `browser-check` uruchamiaj jako `npx ng serve --port 4300 --no-hmr`. Gdy zrzut przeczy źródłu, najpierw zrestartuj serwer (TaskStop + zwolnienie portu, zob. [[ng-serve-po-taskstop-trzyma-port-4200]]), dopiero potem diagnozuj kod. Zrzuty na bramę rób na świeżo uruchomionym serwerze.
