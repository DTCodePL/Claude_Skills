---
name: github-actions-pusta-vars-nadpisuje-domyslna
description: "Nieistniejąca vars.* w GitHub Actions podstawia się jako pusty łańcuch, a pusta zmienna środowiskowa NADPISUJE wartość domyślną z appsettings — konfiguracja wygląda na domyślną, a jest pusta"
metadata: 
  node_type: memory
  type: project
  originSessionId: 3caa1926-4f79-4fec-a001-c20be978df32
  modified: 2026-09-22T16:00:35.478Z
---

`${{ vars.CZEGOS_NIE_MA }}` w workflow **nie jest błędem** — GitHub podstawia pusty
łańcuch. Przekazane dalej jako `-e "Sekcja__Klucz="` daje kontenerowi zmienną
środowiskową o pustej wartości, a binder konfiguracji .NET traktuje pusty łańcuch
jako **wartość podaną** i nadpisuje nim wartość domyślną z `appsettings.json` oraz
z klasy opcji. Efekt: konfiguracja, która wygląda na domyślną, jest w istocie pusta.

**Why:** 2026-09-22 rejestracja na pre-prodzie Zebrani.pl zwracała 500 przy każdym
zgłoszeniu (Bug #2257). `deploy-preprod.yml` przekazywał
`Sms__OtpOriginDomain=${{ vars.SMS_OTP_ORIGIN_DOMAIN }}` **bez `|| env.DEFAULT_…`**,
a zmiennej w repo nigdy nie założono. `appsettings.json` i `SmsOptions` miały
poprawne `localhost:4200`, więc czytanie samego repozytorium niczego nie pokazywało —
prawdę widać było dopiero w `docker inspect … --format '{{range .Config.Env}}'`.

**How to apply:** 1) W workflow **każda** `vars.*` bez wartości zapasowej jest
podejrzana — porównaj z sąsiednimi liniami, bo wzorzec `${{ vars.X || env.DEFAULT_X }}`
jest tu normą i wyłom zwykle jest przeoczeniem. 2) Diagnozując „działa lokalnie, nie
działa na serwerze", **wypisz puste zmienne kontenera**:
`docker inspect <kontener> --format '{{range .Config.Env}}{{println .}}{{end}}' | awk -F= '{if ($2=="") print $1}'`
— puste sekrety bywają normą, ale pusta zmienna niesekretna prawie zawsze jest wadą.
3) Dla ustawienia, którego pustka wywraca funkcję, **dołóż bramkę fail-closed przy
starcie** (wzorzec `SmsConfiguration.Ensure*`): lepiej nie wstać niż wstać i wywracać
każde żądanie. 4) Sprawdź też odwrotny błąd w tym samym pliku: jedna zmienna
z **listą po przecinku** (poprawna dla CORS) wstrzykiwana do ustawień oczekujących
JEDNEGO adresu bazowego daje adresy z przecinkiem w środku, bez żadnego błędu.

Pokrewne: [[zebrani-srodowisko-produkcyjne-mikrus]], [[zebrani-be-analizatory-ograniczaja-ksztalt-dto]]
