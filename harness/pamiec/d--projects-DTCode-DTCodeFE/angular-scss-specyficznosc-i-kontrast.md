---
name: angular-scss-specyficznosc-i-kontrast
description: "Dwie pułapki w DTCodeFE wykryte przy panelu (2026-10-28) — reguła `rodzic > *` w SCSS komponentu wygrywa z klasą dziecka; AXE w specach nie łapie kontrastu, a Aura maluje outlined secondary poniżej AA"
metadata:
  node_type: memory
  type: feedback
  originSessionId: a26e67e8-ca88-46ec-8657-3571d6c2710b
  modified: 2026-10-29T09:23:49.454Z
---

**1. Specyficzność enkapsulacji Angulara.** W SCSS komponentu reguła `.rodzic > *` po kompilacji dostaje atrybut `_ngcontent` i ma specyficzność (0,3,0), więc wygrywa z pojedynczą klasą dziecka `.rodzic__dziecko` (0,2,0). Efekt w `logged-topbar`: rozpórka `flex: 1` nie rosła, a blok użytkownika nie mógł się kurczyć, więc nazwa konta nie dochodziła do prawej krawędzi. Wyjątki od reguły `> *` piszemy jako `.rodzic > .klasa`.

**Why:** błąd siedział w moim B7 i wyszedł dopiero na prośbie o przeniesienie nazwy konta; zielone testy i AXE go nie widziały, wykrył go pomiar położenia w Chrome.

**2. Kontrast.** AXE w specach ma kontrast wyłączony (jsdom nie liczy kolorów), więc problemy kontrastu wychodzą dopiero z pomiaru w przeglądarce. Aura maluje tekst obrysowanego przycisku `severity="secondary"` kolorem surface.500 (jasny) / surface.400 (ciemny), czyli ok. 3:1 — poniżej WCAG AA. `--dt-color-text-muted` od 2026-10-29 (commit 44e7002) mapuje w jasnym motywie na `surface-600` = slate-500 `#5e6a7a` (ok. 5,4:1) — wcześniej `surface-500` = slate-400, 3,1:1. Uwaga: w presecie `surface-N` = `slate-(N-100)`, przesunięcie o jeden stopień — przed oceną kontrastu sprawdź `app.preset.ts`, nie zgaduj z nazw Aury. Dla jednego przycisku ustaw `--p-button-outlined-secondary-color: var(--dt-color-text-secondary)` w jego SCSS (to zmiana tokenu, nie nadpisanie `.p-*`); preset zostawiony, bo dzieli go reszta przycisków aplikacji, także publiczne strony (forsowany ciemny motyw).

**How to apply:** przy każdym nowym ekranie zmierz kontrast tekstów i przycisków w Chrome (jasny i ciemny motyw), a przy regule `> *` w SCSS komponentu sprawdź, czy dzieci z własnym `flex` mają wyjątek zapisany jako `> .klasa`. Powiązane: [[panel-logowania-stan]].
