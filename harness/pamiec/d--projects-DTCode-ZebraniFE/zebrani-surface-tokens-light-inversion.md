---
name: zebrani-surface-tokens-light-inversion
description: "NAPRAWIONE 2026-08-04 — powierzchnie układają się już tak samo w obu motywach; blok wpuszczony bierze content/background, nie chrome"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 91f97195-4a31-4776-bd1d-a438acd56c24
  modified: 2026-08-04T12:56:05.513Z
---

**Ta notatka opisywała wadę, która została naprawiona 2026-08-04. Poniżej stan po naprawie.**

| Token | Light | Dark |
| --- | --- | --- |
| `content/chrome-background` (navbar, stopka) | `#f8eedb` | `#122126` |
| `content/background` (strona) | `#fff9ed` | `#1f3231` |
| `content/raised-background` (karta) | `#fffdf8` | `#253b39` |

Kolejność jest od 2026-08-04 **taka sama w obu motywach**: chrome najdalej od oka, strona pośrodku, karta najbliżej. Głębia rośnie z jasnością w Light i w Dark.

**Skutek praktyczny — zmienił się względem poprzedniej wersji tej notatki.** Blok, który ma się czytać jako **wpuszczony** wewnątrz karty, bierze od 2026-08-04 **`content/background`**: jest ciemniejszy od karty w obu trybach (`#fff9ed` pod `#fffdf8` w Light, `#1f3231` pod `#253b39` w Dark). Wcześniejsza rada, żeby w tej roli używać `content/chrome-background`, **przestała obowiązywać** — była obejściem odwróconej hierarchii, a nie regułą.

**Why:** Do 2026-08-04 `content/background` w Light stało na Cream 50, czyli na najjaśniejszym kroku całego zestawu — jaśniejszym niż karta, która ma się z niego wynosić. W Dark działało, w Light było odwrócone, a tło strony czytało się jako biel wbrew zasadzie marki. Damian zgłosił to przy ekranach odzyskiwania hasła; pomiar potwierdził, że wada siedzi w tokenach, nie w wypełnieniach węzłów. Naprawą była zamiana wartości `content/background` i `content/raised-background` **wyłącznie w trybie Light** — patrz „Sprostowanie" w `DEC-TOKENY-POWIERZCHNI`.

**Otwarte:** `content/hover-background` ma w Light tę samą wartość co tło strony (Cream 100), więc alias `--zeb-surface-alt` przestał odróżniać wpuszczony blok od tła w `logged-layout`, `design-shell`, `typography` i `colors`. Znacznik `TODO(powierzchnie-hover)` w `semantic-colors.ts`, decyzja nie zapadła.

**How to apply:** Zasada, która przetrwała naprawę i jest ważniejsza od samych wartości: **nigdy nie wnioskuj o kolejności jasności z nazwy tokenu** — odczytaj wartości w obu trybach, zanim oprzesz na nich hierarchię. Druga pułapka też została: chrome i karta różnią się w Light niewiele, więc nie planuj układu, którego czytelność zależy wyłącznie od tej różnicy; dokładny stosunek wymaga ponownego pomiaru na `/design/kolory` po zmianie. Powiązane: [[skill-tokens-are-stale]], [[wcag-threshold-scope-before-patch]], [[figma-layout-public-real-slots]].
