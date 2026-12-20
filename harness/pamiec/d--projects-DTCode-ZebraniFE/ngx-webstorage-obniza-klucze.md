---
name: ngx-webstorage-obniza-klucze
description: "ngx-webstorage zapisuje klucze małymi literami, więc surowy getItem z oryginalną wielkością liter chybia"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 5d0cd1b9-743c-43ea-ab1b-4e07bcd2c5c6
  modified: 2026-09-08T11:03:33.600Z
---

`ngx-webstorage` sprowadza nazwy kluczy do **małych liter**. `store('login.protectionRequired', true)`
przy prefiksie `zeb` ląduje w przeglądarce jako `zeb.login.protectionrequired`.

**Why:** Odczyt kontrolny surowym `sessionStorage.getItem('zeb.login.protectionRequired')` zwraca
`null` i wygląda jak dowód, że zapis w ogóle nie nastąpił. Zmierzone 2026-09-08 przy PBI #1381 —
o krok od diagnozy „provider sesji nie działa", podczas gdy round-trip przez sam serwis był poprawny,
bo normalizuje tak samo w obie strony.

**How to apply:** Weryfikując zapis w konsoli albo w Playwrighcie, listuj `Object.keys(sessionStorage)`
zamiast strzelać w konkretny klucz. Do produkcyjnego kodu i tak sięgaj wyłącznie przez
`LocalStorageService` / `SessionStorageService` — surowy dostęp jest w tym projekcie zakazany.

Uwaga przy dokładaniu pamięci sesji: `provideNgxWebstorage` domyślnie ma tu tylko `withLocalStorage()`,
więc `SessionStorageService` wymaga dopisania `withSessionStorage()` **w dwóch miejscach** —
`app.config.ts` i `core/testing/test-providers.ts` (inaczej każdy spec renderujący komponent padnie
na braku providera).
