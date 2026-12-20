---
name: spec-z-index-level-category-select-niestabilny
description: level-category-select.spec (z-index listy wobec maski dialogu) pada w pełnym ng test, a osobno przechodzi — porażka spoza zmiany, nie blokuje odbioru
metadata:
  type: project
---

`src/app/logged/components/level-category-select/level-category-select.spec.ts` › „otwarta lista kategorii ma z-index ponad kreatorem onboardingu i pod maską dialogu PrimeNG” padł w pełnym `npm test` 2026-12-12 (`expected 1014 to be greater than 1090`), a uruchomiony sam (`ng test --include`) dał 4/4. Wcześniejszy pełny przebieg tego dnia przechodził. Wartości z-index nadaje globalny licznik PrimeNG, więc wynik zależy od kolejności i współbieżności speców.

**Why:** fałszywa czerwień w odbiorze fali spoza jej plików kosztuje dochodzenie.

**How to apply:** gdy pełny odbiór FE ma tylko tę porażkę, a fala nie dotyka tego komponentu ani z-index — powtórz spec osobno; zielony = niestabilność, zgłoś na bramie jako poza zakresem. Jeśli wraca regularnie, zaproponuj właścicielowi Bug na stabilizację testu. Pokrewne: [[ds-mirror-spec-nieaktualna-kopia-dokumentacji]].
