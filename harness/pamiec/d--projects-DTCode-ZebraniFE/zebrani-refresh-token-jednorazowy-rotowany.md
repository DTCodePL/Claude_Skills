---
name: zebrani-refresh-token-jednorazowy-rotowany
description: Refresh cookie Zebrani jest jednorazowy i rotowany — jeden zapisany storageState nie obsłuży kilku kolejnych kontekstów przeglądarki
metadata:
  node_type: memory
  type: project
  originSessionId: 6a495ec9-9727-4fe8-955d-6b193ffdb3a3
  modified: 2026-10-04T11:37:20.716Z
---

Access token w Zebrani żyje tylko w pamięci strony, a sesję po przeładowaniu odtwarza ciasteczko `refreshToken` (HttpOnly, `Path=/api`). Ciasteczko jest **jednorazowe i rotowane** przy każdym odtworzeniu sesji. Drugi kontekst Playwrighta, który wczyta ten sam plik `storageState` co pierwszy, dostaje 401 i trafia na logowanie.

**Why:** wyszło 2026-10-04 przy budowie `browser-check` — brief zakładał jeden `storageState` dla całej matrycy zrzutów, a wykonawca obalił tę premisę.

**How to apply:** narzędzie i brief, które otwierają kolejne konteksty z jednej sesji, zapisują ciasteczka ponownie przed zamknięciem każdego kontekstu (`browser-check`: `persistSession()`, same ciasteczka, `origins: []`, żeby motyw z localStorage nie przeciekał). Konteksty z jedną sesją idą po kolei, nie równolegle. Pokrewne: [[zebrani-konta-demo-w-skryptach-seed]], [[browser-check-narzedzie]].
