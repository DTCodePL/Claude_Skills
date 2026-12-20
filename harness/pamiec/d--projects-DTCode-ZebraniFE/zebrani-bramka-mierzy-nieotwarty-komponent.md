---
name: zebrani-bramka-mierzy-nieotwarty-komponent
description: "Para kontrastu dla komponentu, którego pierwsza instancja powstaje dopiero po pomiarze, raportuje zmyślone 1,00:1 zamiast błędu — /design/kolory ma od 2026-08-24 sondę i drugi przebieg"
metadata:
  node_type: memory
  type: project
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T22:57:16.576Z
---

PrimeNG wstrzykuje CSS komponentu dopiero przy powstaniu jego **pierwszej instancji**. Jeśli para bramkująca na `/design/kolory` mierzy token komponentu, który renderuje się **niżej na stronie niż sam pomiar**, tokeny `--p-<komponent>-*` jeszcze nie istnieją: `var()` jest nieprawidłowy, tło i tekst rozwiązują się do tej samej wartości odziedziczonej, a strona podaje **`1,00:1` jako pomiar** — nie błąd, nie „nie zmierzono", tylko liczbę.

Zmierzone 2026-08-24 przy dokładaniu par dla `Tag`: cztery pary raportowały `1,00:1`, bo `Tag` renderuje się na tej stronie wyłącznie w liście wyników, czyli po pomiarze.

**Naprawione w `src/app/public/design/components/colors/colors.ts`** — dwa mechanizmy, oba potrzebne:

1. `resolve()` sonduje **dwiema różnymi wartościami sterującymi**; token nierozwiązany daje `''` → `ratio: null` → czerwone „nie zmierzono" zamiast fikcyjnej liczby.
2. Drugi przebieg pomiaru w `afterNextRender`, gdy instancje komponentów już istnieją.

**Why:** to najgorszy rodzaj usterki narzędzia kontrolnego — bramka nie milczy, tylko **kłamie w stronę bezpieczną**. `1,00:1` jest tak absurdalnie niskie, że wygląda na oczywisty defekt do zbadania, ale równie dobrze mogło trafić w wartość wyglądającą wiarygodnie. Zasada ogólna: **narzędzie pomiarowe musi umieć powiedzieć „nie wiem"**; jeśli nie ma tego stanu, każda jego liczba jest podejrzana.

**How to apply:** dokładając parę do `contrast-pairs.ts`, sprawdź nie tylko, że test przechodzi, ale że para **faktycznie się zmierzyła** — kolumna „nie zmierzono" ma być pusta, a wartości bliskie `1,00` traktuj jako podejrzenie nierozwiązanego tokenu, nie jako wynik. Jeśli komponent nie występuje na stronie **przed** miejscem pomiaru, dodaj jego instancję albo potwierdź, że drugi przebieg go łapie.

Pokrewne: [[zebrani-kontrast-mierz-na-najgorszej-powierzchni]], [[figma-green-audit-false-positives]], [[figma-render-nie-jest-dowodem]], [[color-srgb-ma-skladowe-zero-jeden]]
