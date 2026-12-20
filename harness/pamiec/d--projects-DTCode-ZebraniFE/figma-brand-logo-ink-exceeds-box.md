---
name: figma-brand-logo-ink-exceeds-box
description: "Instancja Brand/Logo w Figmie ma ramkę 120 px, ale maluje 153 px — auto-layout rezerwuje za mało miejsca"
metadata: 
  node_type: memory
  type: project
  originSessionId: 61686369-1292-4f94-8543-12078884e414
  modified: 2026-08-07T08:26:44.326Z
---

W pliku Figma Zebrani.pl instancja `Brand/Logo` w wierszu `Marka` powłoki zalogowanej ma
`width = 120`, ale `absoluteRenderBounds.width = 153`. Grafika wychodzi 33 px poza swoją ramkę
layoutową. Auto-layout rezerwuje tylko 120 px, więc sąsiad ustawiony po prawej stronie logotypu
wchodzi mu w znak, mimo że według liczb w panelu wszystko się mieści.

Zmierzone 2026-08-07 przy przenoszeniu kontrolki zwijania szuflady do wiersza marki
(`Layout/Logged/Desktop`, 240 px). Praktyczny skutek: w wierszu 240 px zostaje po logotypie
tylko 63 px na odstęp, przycisk i padding — najmniejszy przycisk biblioteki
(`Button, Severity=Secondary, Style=Text, Size=Small`, bez etykiety) ma 44 × 36 i węższego
wariantu ikonowego w zestawie **nie ma**.

**Why:** `node.width` kłamie o tym, ile miejsca element naprawdę zajmuje wzrokowo, a to jedyna
liczba, którą widać w panelu i którą zwraca `get_metadata`. Bez pomiaru układ „liczbowo poprawny"
wygląda na zbity.

**How to apply:** Zanim ustawisz cokolwiek po prawej stronie logotypu, odczytaj
`absoluteRenderBounds`, nie `absoluteBoundingBox` ani `width`. Dla wiersza `Marka` sprawdzone
ustawienie to `primaryAxisAlignItems = SPACE_BETWEEN` i `paddingRight = 8` — prawa krawędź
przycisku wypada wtedy na 232 px, czyli równo z prawą krawędzią wierszy nawigacji.
Powiązane: [[figma-measure-text-before-fixed-width]], [[zebrani-figma-file-layout]].
