---
name: prerender-zapieka-origin-lokalnego-serwera
description: "Origin z PlatformLocation/żądania jest fałszywy na trasach Prerender — build zapieka http://localhost:5xxxx w canonical i JSON-LD; absolutne adresy SEO tylko z environment.siteUrl; sprawdzaj dist/, nie testy"
metadata: 
  node_type: memory
  type: project
  originSessionId: 57c2d1a3-097c-4f01-ac71-ed2fae0aa710
  modified: 2026-09-15T12:10:23.760Z
---

2026-09-15 (PBI #2033): `Seo.absoluteUrl` zbudowany na `PlatformLocation` przeszedł 13 testów
jednostkowych i analizę SSR (`INITIAL_CONFIG.url` z `Host`/`X-Forwarded-*`) — i był poprawny
WYŁĄCZNIE dla tras `RenderMode.Server`. Trasy `Prerender` (cały marketing: `/`, `/o-nas`…)
renderują się w czasie `ng build` na lokalnym serwerze z losowym portem, więc `dist/` miał
`<link rel="canonical" href="http://localhost:56707/">` i taki sam `url` w JSON-LD.

**Why:** prerender nie ma żądania, z którego dałoby się odczytać publiczny host; każde źródło
„z żądania” jest tam artefaktem builda. Testy jednostkowe i `tsc` tego nie widzą — dowodem
jest wyłącznie `grep` po `dist/Zebrani/browser/**/index.html`.

**How to apply:** absolutne adresy w SEO (canonical, JSON-LD `url`/`logo`, OG image) biorą origin
z `environment.siteUrl` (prod `https://zebrani.pl`, dev `http://localhost:4200`), nigdy z
`PlatformLocation`/`DOCUMENT.location`. Po każdej zmianie w `core/seo/` sprawdź prerender:
`npm run build` → `grep -o '<link rel="canonical"[^>]*>' dist/Zebrani/browser/o-nas/index.html`.
Pre-prod (`jan211.mikrus.xyz`) świadomie wskazuje kanonicznie na produkcję.

Pokrewne: [[zebrani-ssr-guard-przekierowuje-zalogowanego]], [[ng-serve-hmr-stary-styl-w-browser-check]]
