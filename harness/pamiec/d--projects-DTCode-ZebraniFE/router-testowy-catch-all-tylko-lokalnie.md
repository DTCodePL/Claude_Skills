---
name: router-testowy-catch-all-tylko-lokalnie
description: "Globalny `**` w test-providers.ts przesłania trasy speców (ROUTES multi: globalne pierwsze); NG0205 po kliknięciu routerLink w Angularze 22.2 — catch-all lokalnie w specu"
metadata:
  node_type: memory
  type: feedback
  originSessionId: d8984129-b7f7-412a-9b95-dab688f1a7e4
  modified: 2026-11-13T13:51:21.444Z
---

W ZebraniFE trasy z `src/app/core/testing/test-providers.ts` (`providersFile` buildera testów) stoją w `ROUTES` (provider typu multi) **przed** trasami, które spec dokłada własnym `provideRouter`. Globalny `{ path: '**' }` przechwytuje więc trasy speców. PBI #2701 (2026-11-13): 5 testów ekranu 500 (`server-error-page*.spec.ts`) padło, a przebieg w izolacji speca bez własnych tras był zielony.

Od Angulara 22.2 `RouterLink.onClick` oddaje błąd nawigacji (`NG04002`, adres spoza zaślepek `logowanie`/`panel`) do obsługi błędów aplikacji. Gdy dzieje się to po zniszczeniu TestBed, pojawia się `NG0205` jako nieobsłużony błąd i Vitest kończy przebieg kodem 1, choć wszystkie testy przechodzą. Poprawka: spec, który klika `routerLink`, dokłada lokalnie `TestBed.configureTestingModule({ providers: [provideRouter([{ path: '**', children: [] }])] })` w `beforeEach` (wzorzec z `signal-card.spec.ts` i speców ekranu 500).

**Why:** globalny wariant wybrał właściciel na mojej przesłance („catch-all na końcu listy”), a obalił go dopiero pełny przebieg. Recenzent Gemini `high` dał wtedy fałszywe „bez regresji”.

**How to apply:** zmianę w `test-providers.ts` albo innym globalnym providerze testów walidujesz pełnym `npm test`, nigdy samym specem, który ją wywołał. Nowy spec klikający `routerLink` od razu dostaje lokalny catch-all. Zob. [[vitest-isolate-false-wycieki-miedzy-plikami]].
