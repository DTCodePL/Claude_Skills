---
name: project_jam_removed
description: "Jam.dev usunięty z aplikacji (uznany za zbędny) — automatyczne 500-ki łapie Sentry, nie Jam"
metadata: 
  node_type: memory
  type: project
  originSessionId: 5b87e625-d198-44e5-a1d7-5363af8ad29a
---

Jam.dev (recording-links + custom-logs SDK) **USUNIĘTY 19 VI 2026** na decyzję usera („wypierdol, zbędny").

**Why:** Jam to tylko RĘCZNE zgłaszanie buga (film + console/network + kontekst przeglądarki) i wymaga wtyczki Jam w przeglądarce — NIE łapie błędów sam w tle (filmu z ekranu nie da się nagrać automatycznie: `getDisplayMedia` wymaga gestu usera). Automatyczne 500-ki/wyjątki łapie [[project_sentry_integration]] (BE). Dla naszego use-case „błąd 500 → automatyczne zgłoszenie" Jam nie wnosił nic ponad Sentry.

**How to apply:** Nie wprowadzać Jam ponownie bez wyraźnej prośby. Usunięto: `src/app/shared/services/jam.service.ts`, `inject(JamService)` w `app.ts`, skrypty `js.jam.dev` + meta `jam:team` w `index.html`, pakiety npm `@jam.dev/recording-links` + `@jam.dev/sdk` (`npm uninstall` sprzątnął całe drzewo zależności, m.in. electron/got/fs-extra), wiersz tabeli S2_R6 w `cookie-policy.html` + klucze `S2_R6_*` oraz wzmianki o Jam w `S2_INTRO` / privacy `S4_TEXT`+`S6_TEXT` / DPA `S5_TEXT`+`S6_TEXT` ×4 języki (pl/en/uk/ru). `CONSENT_VERSION` zostawione na **2** (usunięcie narzędzia zawęża zakres zgód → nie wymaga re-promptu; bump tylko niepotrzebnie pytałby wszystkich ponownie). BE bez zmian (Jam był pod kategorią `analytics`, log zgód niezmieniony). Powiązane: [[project_analytics_ga4_clarity]].
