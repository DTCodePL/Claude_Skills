---
name: afternextrender-w-testbed-ignoruje-platform-id
description: "W TestBed afterNextRender wykonuje się także przy PLATFORM_ID 'server' — bramką jest globalna flaga ngServerMode, nie token"
metadata:
  node_type: memory
  type: reference
  originSessionId: a106fe70-8987-41fb-968d-a0ae6c92d8ee
  modified: 2026-09-26T12:45:17.364Z
---

`afterNextRender` w `@angular/core` zwraca NOOP tylko przy `typeof ngServerMode !== 'undefined' && ngServerMode` — fladze ustawianej przez prawdziwy bundle serwerowy. **Nadpisanie `{ provide: PLATFORM_ID, useValue: 'server' }` w TestBed jej nie ustawia**, więc `ApplicationRef.tick()` wykonuje zaplanowane callbacki także w teście „serwerowym”. Zmierzone 2026-09-26 przy Bug #2349 (`ThemeMode`): stary konstruktor z `afterNextRender` po ticku ustawiał sygnał `isDark` na `true` przy `PLATFORM_ID = 'server'`, czego prawdziwe SSR nigdy nie robi.

**Why:** asercja „na serwerze X się nie dzieje” po ticku bada artefakt środowiska testowego, nie SSR — daje fałszywą czerwień albo fałszywy dowód.

**How to apply:** w teście platformy serwerowej asertuj stan **zaraz po `TestBed.inject(...)`, przed tickiem**, a po ticku tylko to, co chroni jawna bramka `isPlatformBrowser` w kodzie (DOM, storage). Kod, który na serwerze ma nic nie robić, bramkuj `isPlatformBrowser`, a nie samym `afterNextRender`. Powiązane: [[node26-localstorage-pusty-w-vitest]], [[rxresource-wisi-w-zoneless-testbed]].
