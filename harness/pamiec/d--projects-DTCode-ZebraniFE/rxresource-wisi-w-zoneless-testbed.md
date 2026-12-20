---
name: rxresource-wisi-w-zoneless-testbed
description: "`rxResource` (Angular 22.1.5) w zoneless TestBed + HttpClientTestingController wisi bezterminowo przy drugim i kolejnym przeładowaniu parametrów — lista sterowana filtrami idzie przez `toObservable` + `switchMap` + `takeUntilDestroyed`"
metadata: 
  node_type: memory
  type: project
  originSessionId: b504c37d-d5ce-48e2-962a-aaca89db395c
  modified: 2026-09-21T18:13:24.255Z
---

Przy stronie „Klienci” (Feature #1573, 2026-09-21) `wykonawca` udowodnił 10 izolowanymi
reprodukcjami (także gołym `signal` bez naszego kodu), że `rxResource` z parametrami zmieniającymi
się z filtrów **nigdy nie kończy** drugiego przeładowania w zoneless `TestBed` z
`HttpTestingController` — specy wiszą, nie padają. Kod produkcyjny w przeglądarce działał.

**Why:** to ograniczenie frameworka/harnessu, nie błąd komponentu; `rxResource` jest w
`AGENTS.md` (FE · Services & HTTP) domyślnym sposobem na odczyty, więc następny wykonawca sięgnie po niego odruchowo
i straci godziny na „wiszące testy”.

**How to apply:** dla list sterowanych parametrami (filtry, stronicowanie serwerowe) używaj
wzorca z `logged/customers/components/customers/customers.ts`: `toObservable(queryParams)` →
`switchMap` (anuluje żądanie w locie jak `rxResource`) → `takeUntilDestroyed`, ze stanem w
sygnałach (`resourceValue`, `resourceLoading`, `reloadTicket`) i **kluczem zapytania** czyszczącym
starą odpowiedź przy zmianie trybu/programu (inaczej stare wiersze A pokazują się pod B, a szablon
trybu programu rzuca na `programContext()!`). `httpResource`/`rxResource` zostają dla zasobów
bez parametrów (jak `SellersApi.list()`). Udokumentuj odstępstwo w JSDoc klasy.
Pokrewne: [[zebrani-testy-jednostkowe-nie-lapia-cyklu-di]], [[angular22-pulapki-kody-qr]].
