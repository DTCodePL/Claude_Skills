---
name: raport-bez-do-sprawdzenia
description: W raportach i audytach nie zostawiaj punktów „do sprawdzenia” — rozstrzygnij je w kodzie albo w przeglądarce (PRE)
metadata:
  node_type: memory
  type: feedback
  originSessionId: a847848a-be4b-4abd-bf3e-252fabf6d5c8
  modified: 2026-12-21T15:14:48.637Z
---

Właściciel nie przyjmuje w raporcie kategorii „do sprawdzenia” ani „nie da się rozstrzygnąć”: każdy punkt rozstrzygam sam, w kodzie albo w przeglądarce (browser-check na PRE), zanim oddam raport (2026-12-21, audyt Figmy).

**Why:** „masz to sprawdzić, masz nawet włączoną przeglądarkę” — punkt bez rozstrzygnięcia przerzuca pracę na właściciela, choć narzędzia są pod ręką.

**How to apply:** gdy konto demo nie ma danych do pokazania stanu, szukam dowodu w kodzie (szablon, tokeny, warunek) albo innego konta z seedów; jako blokadę zgłaszam tylko to, czego naprawdę nie da się zobaczyć ani wyczytać z kodu, z powodem. Audyt makiet zawsze kończy zderzenie z aplikacją ([[audyt-figmy-ocenia-ui-ux-nie-tresc-makiet]]).
