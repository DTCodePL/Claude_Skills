---
name: qas-fetch-z-konsoli-wymaga-authorization
description: Przypadek QA Sphere wołający /api/* przez fetch w konsoli DevTools musi kazać skopiować nagłówek Authorization z karty Network — token Zebrani żyje tylko w pamięci
metadata:
  node_type: memory
  type: feedback
  originSessionId: 93e569eb-964b-437d-8595-9bb8c18b8d31
  modified: 2026-11-03T22:19:55.577Z
---

W Zebrani `accessToken` żyje wyłącznie w pamięci aplikacji (`src/app/core/session/session.ts`, sygnał `token`). Ciasteczko niesie tylko token odświeżania, a `/api/*` wymaga `Authorization: Bearer …` (dokłada go `auth.interceptor.ts`). Goły `fetch('/api/…')` wpisany w konsolę DevTools dostaje więc **401**, a krok przypadku manualnego jest niewykonalny.

Wzorzec do przypadku, który odpytuje API z konsoli:
- skopiuj wartość nagłówka `Authorization` z dowolnego żądania `/api/` na karcie Network;
- wyślij `fetch(url, { headers: { Authorization: '<skopiowana wartość>' } })`;
- token żyje ok. 15 minut — po 401 odśwież stronę (F5) i skopiuj świeży;
- przy dwóch kontach token każdej karty kopiuje się osobno.

Uwaga do lintu: `qas.py lint` odrzuca spację na brzegu kodu inline, więc „`Bearer `” trzeba zapisać jako „`Bearer` i spacja”.

**Why:** PBI #1633 (2026-11-03) — J22 i J23 przeszły `lint`, autora (Spark `max`) i recenzję Gemini B, a i tak miały kroki niewykonalne. Wykrył to dopiero architekt przy triażu. Ten sam błąd dotyczy też wywołań `curl` bez Bearera; zob. [[zebrani-konta-demo-w-skryptach-seed]].

**How to apply:** w briefie autora QA Sphere podaj ten wzorzec od razu. Przy odbiorze pliku zrób `grep fetch(` i sprawdź, że każde wywołanie ma `Authorization`.
