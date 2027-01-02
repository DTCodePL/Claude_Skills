---
name: zebrani-stripe-konto-testowe
description: "Zebrani ma konto Stripe w trybie testowym z kluczem w lokalnej konfiguracji BE — używaj go do prób płatności (Checkout PLN karta+BLIK, harmonogramy, zegary testowe); co na nim działa"
metadata:
  node_type: memory
  type: reference
  originSessionId: f66093b7-4a52-46a1-8f83-35a82ab442c2
  modified: 2026-10-12T16:40:27.156Z
---

Zebrani ma **konto Stripe w trybie testowym** (fikcyjne pieniądze). Klucz testowy leży w `ZebraniBE\ZebraniBE\appsettings.Development.json` (sekcja `Stripe`). **Tego pliku nie otwieraj ani nie drukuj** — program próby wczytuje go w pamięci przez `ConfigurationBuilder` i maskuje klucz na wyjściu. Damian chce, żeby konto zostało do kolejnych prób (2026-10-05); obiektów na nim nie sprzątaj bez jego prośby.

Sprawdzone na nim 2026-10-04/05 (PBI #1603), Stripe.net 52.1.0, API `2026-06-24.dahlia`:
- Checkout `mode=payment` w PLN z `["card","blik"]` — BLIK włączony. Minimum **2,00 zł** (`amount_too_small` poniżej). `ExpiresAt` musi być < 24 h; dolna granica 30 min nie jest egzekwowana.
- Subskrypcje z cenami inline (`PriceData`) od razu `active`, `billing_mode = flexible`; harmonogramy (`FromSubscription`, fazy, `release`) i **zegary testowe** do symulacji odnowienia działają.
- Płatność: karta `4242 4242 4242 4242` na stronie Checkout, `pm_card_visa` przy zakładaniu klienta z API.

Lokalny BE z prawdziwym Stripe: `Stripe__Enabled=true` + niepusty `Stripe__WebhookSecret`. Z placeholderem nie ma webhooków (rozliczenie ścieżką pull). **Prawdziwe webhooki lokalnie (sprawdzone 2026-10-12, PBI #2705):** `$env:Stripe__WebhookSecret = (stripe listen --project-name zebrani --print-secret)` w procesie BE (nigdy nie drukuj) + w tle `stripe listen --project-name zebrani --events invoice.paid --forward-to http://localhost:5193/api/payments/webhook`, log maskowany (`whsec_`). Listener podaje zdarzenia w API `2026-08-26.dahlia`, a SDK jest na `2026-06-24.dahlia` — przechodzą (ta sama rodzina `dahlia`, 200). Skrypt startowy: `be-stripe.ps1` w scratchpadzie sesji 5bce482d (`dotnet run -c Release --launch-profile http`, żeby nie blokować `bin\Debug`).

Przeglądarka (Payment Element, Playwright CLI w Sparku, 2026-10-12): ramka ma polski tytuł „Bezpieczne pole wprowadzania płatności”; `find` widzi węzły ramki z refami (`f4e31`), lokator: `locator('iframe[title="Bezpieczne pole wprowadzania płatności"]').contentFrame().getByRole('textbox', { name: 'Numer karty' })` (też „Data ważności”, „Kod bezpieczeństwa”). Karta odrzucana `4000 0000 0000 0002` → element sam pokazuje „Karta została odrzucona.”. Na `/logowanie` `getByLabel('Hasło')` trafia też w „Pokaż hasło” — celuj `getByRole('textbox', { name: 'Hasło' })`. Konta do prób zakładaj SQL-em jako kopie konta demo (`Customers` + `Accounts` + `AccountRoles`, e-mail `@example.test`), nie zmieniaj kont demo.

**Klucz publiczny — z profilu `zebrani` Stripe CLI (od 2026-10-12).** Lokalna konfiguracja NIE ma `Stripe:PublishableKey`; bez niego przy `Stripe__Enabled=true` każdy widżet w przeglądarce (Payment Element zakupu z konta PBI #2705, zmiana metody płatności, zapłata zaległości) dostaje 502 `PAYMENT_PROVIDER_ERROR`. API Stripe klucza `pk_test_…` nie zwraca — ale Stripe CLI (`stripe.exe`, winget) ma go w `~/.config/stripe/config.toml`, sekcja `[zebrani]` → `test_mode_pub_key` (konto `acct_1UDUejFm99VR2IMy` „Zebrani sandbox”, ważne do 2027-01-10). **Nie prosisz Damiana o klucz** — czytasz go stamtąd w pamięci i podajesz tylko procesowi BE jako `Stripe__PublishableKey`, maskując `pk_|sk_|whsec_` na wyjściu. Pułapka: sekcja `[default]` to „TachoPing sandbox” (`acct_1TlywcC65FWXjHHU`) — inne konto niż klucz tajny BE, jego `pk` nie zadziała; zawsze sprawdź `account_id`. Po wygaśnięciu: `stripe login --project-name zebrani` (w tym środowisku CLI jest nieinteraktywne — drukuje `browser_url` + kod i `next_step` z `--complete`; link wygasa w kilka minut, więc pętla `--complete` w tle zaraz po wygenerowaniu, Damian klika „Allow access” i wybiera Zebrani sandbox). Ten sam profil da prawdziwy `whsec` do webhooków lokalnie: `stripe listen --project-name zebrani --forward-to …`. Sprawdzone 2026-10-12: `GET offer` → `pk_test_…`, `POST` startu zakupu z konta → `pi_…_secret_…`, ponowny klik z tym samym zamówieniem → ta sama próba i sekret. Od 2026-10-12 PRE działa na tym samym koncie (prawdziwy Stripe w trybie testowym), patrz [[zebrani-preprod-stripe-sandbox-wlaczony]].

Narzędzie zakładające abonament testowy w Stripe i na lokalnym koncie właściciela (setup / verify / cleanup): `D:\projects\DTCode\_narzedzia\stripe-e2e-zebrani` (README w środku). Po resecie bazy jego `state.json` jest nieaktualny.

## Zaległość na żądanie przy `billing_mode: flexible` (zmierzone 2027-01-02, #4274)

Opłacony okres jest zapamiętany przy pozycji abonamentu, więc zaległości **nie dają**: przesunięcie kotwicy, `trial_end=now`, krótki okres próbny ani przejście na rok z `proration_behavior=none`. Unieważniona faktura dalej odlicza swoją kwotę. Działa ta kolejność:

1. karta `pm_card_chargeCustomerFail` (końcówka 0341) jako domyślna;
2. usuń starą pozycję i dodaj nową z `price_data` na 0 zł i `proration_behavior=none` (cena założona przez aplikację jest nieaktywna, dlatego `price_data`);
3. zmień jej cenę na właściwą z `billing_cycle_anchor=now` i `proration_behavior=always_invoice`: powstaje faktura na pełną kwotę, karta odmawia, abonament przechodzi w `past_due`.

Okresu próbnego nie da się skończyć bez przesunięcia dnia rozliczenia (Stripe odmawia), więc abonament z bliskim odnowieniem **i** kwotą zakładaj od razu z datą początku w przeszłości, nie przez okres próbny. Ceny tygodniowej nie używaj: serwer Zebranych przyjmuje tylko miesiąc i rok.
