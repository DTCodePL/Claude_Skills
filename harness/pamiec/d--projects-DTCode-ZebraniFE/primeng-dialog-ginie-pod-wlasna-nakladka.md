---
name: primeng-dialog-ginie-pod-wlasna-nakladka
description: "Własna warstwa pełnoekranowa nad z-index 1101 chowa każdy dialog PrimeNG — bez błędu, bez śladu"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1abf6737-45f6-46ea-a8e1-513dc86ab556
  modified: 2026-09-10T00:41:21.813Z
---

Dialogi PrimeNG (`p-confirmdialog`, `p-dialog`) są doklejane do `<body>` i dostają
`z-index` z własnej skali — zmierzone: maska **1101**. Własna nakładka pełnoekranowa
z wyższym `z-index` (u mnie 2000) chowa je **w całości i po cichu**: element jest w DOM,
ma `role="alertdialog"`, `aria-modal`, pułapkę fokusu i pełną geometrię, a na ekranie nie
ma ani piksela. Nic nie zgłasza błędu — aplikacja wygląda, jakby przycisk „nie działał".

**Dowód różnicowy:** `document.elementFromPoint(x, y)` w ŚRODKU prostokąta dialogu.
Jeśli zwraca Twój komponent zamiast dialogu, to jest ta usterka. Sam `getBoundingClientRect`
i `getComputedStyle` pokażą wszystko poprawne i wprowadzą w błąd.

**Reguła:** własna warstwa modalna musi stać **poniżej** warstwy modalnej PrimeNG (bezpiecznie
~1090), a nie „ponad wszystkim". Dialog wywołany Z TEJ warstwy ma ją przykrywać — inaczej nie
da się go ani zobaczyć, ani kliknąć.

**To samo dotyczy RODZEŃSTWA.** Arkusz dolny renderowany obok nakładki (a nie w niej) walczy
z nią o warstwę w tym samym kontekście układania — jego domyślne 1000/1001 przegrywa. Warstwę
arkusza trzeba wtedy wystawić jako zmienną CSS i podnieść u konsumenta.

**Wyjątek, który myli diagnozę:** nakładki renderowane W DRZEWIE komponentu (`p-select`
z panelem inline) podlegają kontekstowi układania Twojej warstwy i działają poprawnie także
przy zawyżonym `z-index`. Działający select nie jest dowodem, że dialogi też działają.

Zmierzone 2026-09-10 na kreatorze Owner Onboarding — patrz [[zebrani-primeng-drawer-brak-role-dialog]].
