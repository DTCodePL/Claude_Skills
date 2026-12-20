---
name: cloudflare-cache-krawedzi-pre-zebrani
description: "Cloudflare przed pre.zebrani.pl cache'uje .ico/.txt/.svg/.woff2 wg max-age z originu, a .json/.wasm/HTML przepuszcza (DYNAMIC); zmiana nagłówków nie czyści krawędzi"
metadata:
  node_type: memory
  type: reference
  originSessionId: 15e6d24a-e4c7-4697-9965-b3a3eb1b5e76
  modified: 2026-09-25T18:25:26.619Z
---

`pre.zebrani.pl` stoi za Cloudflare (nagłówek `Server: cloudflare`). Zmierzone 2026-09-25 `curl -D -`:

- `/favicon.ico` → `cf-cache-status: HIT`, `Age: 200596` — krawędź trzyma pliki o „statycznych” rozszerzeniach (ico, txt, svg, woff2, obrazy) zgodnie z `Cache-Control` z originu; przy starym `max-age=31536000` — rok.
- `/assets/i18n/*.json`, `/wasm/*.wasm`, HTML z SSR → `cf-cache-status: DYNAMIC` — Cloudflare ich nie cache'uje, więc „stara wersja” takiego pliku siedzi w przeglądarce, nie na krawędzi.

**Jak stosować:** gdy po wdrożeniu użytkownik widzi stary zasób, najpierw sprawdź `cf-cache-status` i `Age` — HIT oznacza krawędź (potrzebny Purge w panelu Cloudflare, robi właściciel), DYNAMIC oznacza cache przeglądarki. Zmiana `Cache-Control` na originie nie usuwa wpisów już zapisanych ani na krawędzi, ani w przeglądarkach — telefon z wpisem „świeżym na rok” nie zapyta serwera; stąd w Bug #2316 loader tłumaczeń z `fetch` `cache: 'no-cache'` (+ `force-cache` jako zapas przy błędzie sieci).

Powiązane: [[zebrani-srodowisko-produkcyjne-mikrus]]
