---
name: zebrani-nieistniejacy-token-odstepu-daje-zero
description: "Skala --zeb-space-* to 1/2/3/4/6/8/12 — nieistniejący stopień (np. --zeb-space-5) nie psuje builda ani lintu, tylko po cichu daje 0"
metadata:
  node_type: memory
  type: project
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-28T13:30:26.825Z
---

Skala odstępów w `src/app/theme/foundations.scss` ma tylko `--zeb-space-1/2/3/4/6/8/12` (0,25–3 rem). **Nie ma 5, 7, 10.** `var(--zeb-space-5)` bez wartości zastępczej jest nieważny w chwili obliczania, więc `gap`/`margin` spada do wartości początkowej (0). Stylelint, eslint, build i testy jsdom przechodzą na zielono.

Zmierzone 2026-09-28 (PBI #1761, zakładka „Program” w Ustawieniach): trzy użycia `--zeb-space-5` w `program-info.scss` były prawdziwą przyczyną „braku odstępu między polami”. Diagnoza w przeglądarce wskazywała na brakujący margines, a nie na token.

**Why:** wykonawca mapuje wartość z Figmy (np. 20 px) na „najbliższy” token przez zgadnięcie nazwy, a nie przez odczyt skali.

**How to apply:**
- W briefach z makietą wypisuj skalę wprost (1/2/3/4/6/8/12).
- Przy rozjeździe „brak odstępu” najpierw zgrepuj `--zeb-space-(5|7|9|10|11)`, a dopiero potem szukaj innych przyczyn.
- Wartość spoza skali → najbliższy istniejący stopień + adnotacja w raporcie.

Powiązane: [[skill-tokens-are-stale]], [[zebrani-fe-primeng-first-minimal-custom-css]].
