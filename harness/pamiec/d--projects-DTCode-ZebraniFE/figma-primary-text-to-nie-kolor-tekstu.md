---
name: figma-primary-text-to-nie-kolor-tekstu
description: "W bibliotece Figmy Semantic/text/primary-text to Wasabi (readable primary), a kolor tekstu niesie Semantic/text/default-text"
metadata: 
  node_type: memory
  type: project
  originSessionId: 09dffb35-6db4-4fb3-9c40-4dd9fbe9d79f
  modified: 2026-09-10T21:23:38.526Z
---

W kolekcji `Zebrani PrimeNG` nazwy w gałęzi `Semantic/text/*` czytają „primary" jako **kolor
marki**, nie jako „główny". Zmierzone 2026-09-10 w pliku Zebrani.pl:

| Zmienna | Light | Dark | Odpowiednik w kodzie |
| --- | --- | --- | --- |
| `Semantic/text/primary-text` | Wasabi 800 | Wasabi 300 | `zebrani.readablePrimaryColor` |
| `Semantic/text/default-text` | Ink 900 | Cream 50 | `text.color` / `--zeb-text` |
| `Semantic/text/secondary-text` | Ink 600 | Ink 300 | `text.mutedColor` / `--zeb-text-muted` |
| `Semantic/text/on-dark-plate` | biel | biel | tekst na zawsze-ciemnej płycie |

**Why:** pójście za nazwą wiąże tytuły i etykiety z zielenią CTA zamiast z kolorem tekstu —
błąd, którego nie widać w skrypcie ani w zielonym audycie, bo wiązanie jest poprawne, tylko
prowadzi do innego tokenu. To ten sam mechanizm co
[[zebrani-help-text-token-to-indigo]] i [[brief-nie-awansuj-jednego-pomiaru-na-regule]].

**How to apply:** zanim zwiążesz cokolwiek w `Semantic/text/*`, rozwiąż `valuesByMode` dla obu
trybów (aliasy przez `getVariableByIdAsync`) i porównaj z presetem w `src/app/theme`. Nazwa nie
jest dowodem. Zmienne są biblioteczne, więc `getLocalVariableCollectionsAsync()` zwraca dla nich
pustkę — identyfikatory zbieraj z węzłów już związanych na stronie
([[zebrani-warstwa-semantyczna-w-bibliotece]]).

Osobna pułapka z tego samego dnia: `Semantic/utility/primary-transparent` istnieje w pliku
w **dwóch** obiektach o tym samym `key` — `/3732:270` (Dark: Wasabi 300 @18%) i `/3890:3`
(Dark: Wasabi 900 @42%). Z kodem zgadza się nowszy `/3890:3`; oba są w użyciu na stronie
`Logged/Owner/Onboard`. Patrz [[figma-konsument-zwraca-migawke-publikacji]].
