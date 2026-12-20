---
name: mplrt-atrapy-api-ssr
description: "MPLRT strona publiczna: atrapy route nie łapią list przy pełnym goto (SSR transfer cache); błąd mapy wymaga zawieszonego żądania"
metadata:
  node_type: memory
  type: reference
  originSessionId: f205bd27-606d-4904-8912-c39f788e1522
  modified: 2026-12-12T19:02:39.124Z
---

Na stronie publicznej MPLRT (SSR z `withHttpTransferCacheOptions`) pełne `goto` nie wysyła z przeglądarki `GET /api/public/regulations` ani `/api/public/schedule`, bo lista przychodzi w HTML. Atrapa `route` (pusta lista, błąd 500) działa dopiero przy nawigacji klienckiej: strona główna, potem klik w link menu.

Błąd mapy na Dojeździe: `route.abort()` nie wystarcza, bo przerwana ramka i tak zgłasza `load`. Działa zawieszone żądanie (`r => new Promise(() => {})`) i odczekanie 15 s (`MAP_LOAD_TIMEOUT_MS`).

pwcli `run-code` wymaga formy `async page => ...` i nie ma `setTimeout`.

Źródło: pomiar B1c przy Bugach #3534 (12.12.2026). Każdy brief przeglądarkowy z atrapami stanów list albo mapy ma to podać wprost. Powiązane: [[mplrt-preprod-jan211]].
