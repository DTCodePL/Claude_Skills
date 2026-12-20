---
name: zebrani-kreator-blokuje-nawigacje-playwrighta
description: Otwarty kreator onboardingu wystawia beforeunload i zawiesza browser_navigate na 60 s bez czytelnego bledu
metadata: 
  node_type: memory
  type: project
  originSessionId: 69fc1625-d7cf-4b73-9dc9-2c05d67646ea
  modified: 2026-09-10T20:44:47.417Z
---

Gdy w `/panel` stoi otwarta nakladka kreatora onboardingu z niezapisanym stanem, **kazde
`browser_navigate` Playwrighta wisi do timeoutu** (`navigating to..., waiting until
"domcontentloaded"`), i tak przy kazdej probie.

**Why:** kreator rejestruje `beforeunload`. Przegladarka pokazuje natywny dialog potwierdzenia,
ktorego snapshot Playwrighta **nie raportuje** — w wyniku widac wylacznie TimeoutError, wiec
diagnoza idzie w strone „dev server sie przebudowuje" albo „aplikacja padla". `curl` na ten sam
adres zwraca `200` w 0,4 s, co utwierdza w blednej hipotezie. Zmierzone 2026-09-10: trzy
przebiegi po 60 s stracone, zanim `browser_close` pokazal `["beforeunload" dialog]` w sekcji
`Modal state`.

**How to apply:** przy pierwszym niewyjasnionym timeoucie nawigacji wywolaj `browser_close` —
to on ujawnia zablokowany dialog. Potem `browser_navigate` na nowa karte dziala normalnie.
Taniej: przed nawigacja zamknij kreator jego wlasnym „X", zamiast liczyc na przeladowanie.

Powiązane: [[ng-serve-hmr-stary-styl-w-browser-check]], [[theme-dark-test-przez-przelacznik]]
