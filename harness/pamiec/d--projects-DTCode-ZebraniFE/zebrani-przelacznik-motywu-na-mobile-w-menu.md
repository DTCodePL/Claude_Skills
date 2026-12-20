---
name: zebrani-przelacznik-motywu-na-mobile-w-menu
description: W panelu na mobile przycisk „Przełącz motyw” jest ukryty (0×0) — motyw zmienia się przez „Menu użytkownika” → switch „Ciemny motyw”
metadata:
  node_type: memory
  type: project
  originSessionId: 6a495ec9-9727-4fe8-955d-6b193ffdb3a3
  modified: 2026-10-04T11:37:24.941Z
---

W `LoggedLayout` przy szerokości 360 px przycisk `Przełącz motyw` istnieje w DOM, ale ma rozmiar 0×0, więc kliknięcie Playwrighta po nim nie przechodzi. Na mobile motyw przełącza się przez przycisk `Menu użytkownika`, a potem `role=switch` o nazwie `Ciemny motyw`. Na desktopie działa sam przycisk `Przełącz motyw`. Klasa motywu ciemnego: `app-dark` na `<html>`.

**Why:** brief fali 1 `browser-check` zakładał jeden przełącznik dla obu viewportów; wykonawca obalił tę premisę 2026-10-04.

**How to apply:** scenariusz zrzutów 2×2 opisuje przełącznik osobno per viewport (`theme.toggleByViewport.mobile`), a brief dla workera z Playwright MCP każe przełączać motyw na mobile przez menu użytkownika. Motyw zmieniaj kliknięciem, nie ręcznym dopisaniem klasy: [[theme-dark-test-przez-przelacznik]].
