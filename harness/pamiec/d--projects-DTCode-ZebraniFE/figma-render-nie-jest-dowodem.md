---
name: figma-render-nie-jest-dowodem
description: Zrzut z Figmy nie jest powtarzalny — jako dowód regresji daje fałszywe alarmy; używaj odcisku strukturalnego
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7e6b6e11-c9f9-4c32-a901-a49c004c6a29
  modified: 2026-08-09T17:41:40.449Z
---

**Eksport PNG z Figmy nie jest powtarzalny dla części węzłów.** Zmierzone 2026-08-09: `KodPelnoekranowy` zwrócił dwa różne rendery **w jednym skrypcie**, a sześć ekranów „zmieniło się" wobec pierwszego pomiaru mimo braku jakiejkolwiek zmiany. Pierwszy pomiar był artefaktem zimnego renderu.

Konsekwencja: porównanie „zrzut przed / zrzut po" jako dowód, że migracja niczego nie zepsuła, **produkuje fałszywe alarmy** i potrafi wysłać kogoś w wielogodzinne szukanie nieistniejącej regresji.

**Wiarygodny dowód to odcisk strukturalny**, zbierany odczytem: tożsamość komponentu każdego węzła, wartości osi wariantów, treść tekstów, geometria każdego dziecka. Do tego A/B **w jednej sesji skryptu** — przywróć na chwilę stary stan, zrób render, przywróć nowy, zrób render, porównaj. Renderów z dwóch osobnych wywołań nie porównuj.

Zrzut zostaje przydatny jako **kontrola wzrokowa dla człowieka** — „czy to wygląda sensownie" — ale nie jako oracle w audycie.

**Why:** Przy migracji 220 instancji pieczątek audyt oparty na zrzutach wskazał sześć nieistniejących regresji. Dopiero A/B w jednej sesji pokazało, że render po migracji jest identyczny z renderem starego mechanizmu, a rozjeżdżał się wyłącznie pierwszy, zimny pomiar.

**How to apply:** W briefie dla subagenta pisz „udowodnij odczytem, nie zrzutem" i wymieniaj konkretne pola do porównania. Zrzut zamawiaj osobno, jako materiał do obejrzenia. Powiązane: [[figma-green-audit-false-positives]], [[figma-hidden-frames-dont-reflow]], [[figma-instancja-narzuca-geometrie]].
