---
name: figma-paint-opacity-silently-dropped
description: Krycie ustawione w rozłożonym paincie ze setBoundVariableForPaint przepada bez błędu — używaj node.opacity
metadata: 
  node_type: memory
  type: project
  originSessionId: b65aa195-ebc1-4159-89cf-e3023bf8acba
  modified: 2026-08-11T17:20:47.786Z
---

**Alfa bywa różna w każdym trybie.** `Semantic/surfaces/mask` ma `0,45` w Light i `0,72` w Dark. Węzeł skopiowany z wariantu jasnego do ciemnego przejdzie audyt sprawdzający samo związanie zmiennej — bo paint jest związany — i po cichu wyrenderuje jasne przyciemnienie na ciemnym ekranie. Zasiewaj paint wartością rozwiązaną osobno dla każdego trybu i mierz krycie na wariancie, nie na komponencie. Zmierzone 2026-08-11 przy arkuszach mobilnych Owner Onboarding.

`{...figma.variables.setBoundVariableForPaint(paint, 'color', v), opacity: 0.13 }` **nie ustawia krycia**. Skrypt kończy się sukcesem, a odczyt `node.fills` pokazuje `opacity: 1` na każdym wypełnieniu. Nie ma ostrzeżenia — wykryjesz to wyłącznie zrzutem ekranu albo odczytem `fills`.

Działa za to **krycie węzła**: `node.opacity = 0.07`.

To ma konsekwencję projektową w Zebrani.pl. Skala `surface/*` **nie jest symetryczna między motywami** — zmierzone wobec `content/background`:

| token        | Light | Dark     |
| ------------ | ----- | -------- |
| `surface/100` | 1,00  | 10,84    |
| `surface/200` | 1,10  | **8,51** |
| `surface/300` | 1,28  | 5,95     |

Czyli żaden `surface/*` nie daje delikatnej tekstury w obu motywach naraz: w Light `surface/200` jest ledwie widoczny, w Dark krzyczy. Właściwe rozwiązanie dla subtelnego wzoru to **wypełnienie związane z `text/color`** (poprawnie odwraca się Ink ↔ Cream) plus `node.opacity` ok. `0.07` — bez dokładania nowego tokenu koloru, czego CLAUDE.md zabrania robić jednostronnie.

**Why:** Pasy zebry na ekranie 404 wyszły jako niemal czarne zamiast 13-procentowego Inku, a po przejściu na `surface/200` ciemny motyw zrobił się jaskrawy. Oba objawy mają jedną przyczynę: fałszywe założenie, że krycie paintu i skala powierzchni zachowują się przewidywalnie.

**How to apply:** Krycie ustawiaj na węźle, nigdy w rozłożonym paincie. Zanim wybierzesz token na teksturę, zmierz jego kontrast wobec tła **w obu trybach** — alias schodzi do kolekcji `Primitives`, która ma własny identyfikator trybu, więc rozwiązując go ręcznie trzeba użyć klucza z docelowej kolekcji, a nie `19:1`/`19:2`. Powiązane: [[figma-motion-not-in-instances]], [[zebrani-surface-tokens-light-inversion]], [[skill-tokens-are-stale]].
