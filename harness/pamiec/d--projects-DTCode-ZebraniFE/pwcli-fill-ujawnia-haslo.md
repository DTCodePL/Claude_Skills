---
name: pwcli-fill-ujawnia-haslo
description: "Playwright CLI `fill` odsyła wygenerowany kod z wpisaną wartością jawnie — hasło z $env trafia do transkryptu workera i do dostawcy modelu"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 304f97e8-ce50-4c46-903e-c58897c0b282
  modified: 2026-11-03T08:30:05.734Z
---

`pwcli … fill "getByLabel('Hasło')" $env:BC_PASSWORD` nie chroni hasła. CLI odpowiada wygenerowanym kodem Playwrighta z wartością wpisaną jawnie. Treść tej odpowiedzi trafia do kontekstu workera, czyli do dostawcy modelu (Muse/Meta), oraz do lokalnego `session.jsonl` muse. Zmierzone 2026-11-03 (Bugi #2686/#2689/#2559): BEFORE i AFTER Sparka — po 2 wystąpienia hasła `wlasciciel.demo` w sesjach muse; logi `worker-status\logs` bez wystąpień. Wykrył to sam worker w sekcji „co błędne w specyfikacji”.

**Why:** brief zakazywał wypisywania hasła, ale to narzędzie je wypisuje. Zmienna środowiskowa chroni tylko linię polecenia, nie odpowiedź CLI.

**How to apply:** w briefie przeglądarkowym z logowaniem (linia Muse/pwcli) worker nie wpisuje hasła sam. Architekt loguje się wcześniej i przekazuje gotowy stan sesji, np. przez `browser-check --keep-auth` / `state-save` → `state-load` w workerze. Jeśli się nie da, zgłoś właścicielowi, że hasło konta testowego przejdzie przez dostawcę modelu. Dotyczy też [[playwright-cli-pomiar]] i [[zebrani-konta-demo-w-skryptach-seed]].

**Powtórka 2026-11-05 (Feature #1690, worker lokalnych przepływów Kontaktów):** architekt znów przekazał hasło `administrator.demo` przez `BC_PASSWORD` zamiast stanu sesji — worker ponownie zgłosił to w „co błędne”. Przed briefem przeglądarkowym z logowaniem najpierw `browser-check --keep-auth` (architekt), potem `state-load` w briefie; ten wpis czytaj, zanim napiszesz sekcję „Logowanie”.
