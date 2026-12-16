# browser-check

Małe narzędzie Node (ESM, bez kroku budowania) do szybkiego, deterministycznego sprawdzenia lokalnie
uruchomionej aplikacji webowej po implementacji. Tryb **matrix** robi macierz zrzutów ekranu
(rozmiary okna × motyw Light/Dark) dla listy tras i raportuje błędy konsoli oraz sieci.
Tryb **flows** (pętla Playwright + model decyzyjny Jev) to osobny moduł `lib/flows.mjs` — opis w [FLOWS.md](FLOWS.md).
Gdy raport nie rozstrzyga, wchodzi worker przeglądarkowy — w linii Muse przez Playwright CLI (`pwcli`),
w Gemini i Codexie przez Playwright MCP — opis w [CLI-WORKER.md](CLI-WORKER.md).

## Uruchomienie

```powershell
cd D:\projects\DTCode\Claude_Skills\browser-check
$env:BC_LOGIN = 'wlasciciel.demo@zebrani.pl'; $env:BC_PASSWORD = '...'
node browser-check.mjs examples/zebrani-panel.json
```

```
node browser-check.mjs <scenario.json> [--out <dir>] [--only matrix|flows] [--headed] [--keep-auth]
```

| Opcja         | Znaczenie                                                                                     |
| ------------- | --------------------------------------------------------------------------------------------- |
| `--out <dir>` | Katalog wyników. Domyślnie `<katalog narzędzia>\out\<RRRRMMDD-HHMMSS-mmm>-<4 znaki hex>` (czas lokalny, unikalny). Pusta wartość, istniejący plik albo katalog z `report.json` to błąd użycia (kod 2). |
| `--only`      | `matrix` albo `flows` — uruchamia tylko wskazany tryb.                                        |
| `--headed`    | Tylko włącza tryb z oknem (nie ma odwrotności; bez flagi decyduje `browser.headless`).        |
| `--keep-auth` | Zostawia `<out>\.auth\storage-state.json` (domyślnie usuwany po przebiegu).                   |

Wymagania: Node 26, `playwright` (zależność z `package.json`) i zainstalowany Google Chrome
(`browser.channel: "chrome"`). Narzędzie **nie pobiera** przeglądarek.

### Kody wyjścia

- `0` — wszystko w porządku.
- `1` — błąd któregokolwiek zrzutu, nieudane logowanie, przejście (flow) ze statusem innym niż `PASS` albo z błędem
  artefaktu (`artifactError` — nieudany zrzut końcowy),
  przekroczenie `timeoutMs` (`aborted: "TIMEOUT"`), nieudany start przeglądarki albo nieudany zapis
  `report.json` (komunikat na stderr).
- `2` — błąd użycia lub scenariusza (brak pliku, zły JSON, błąd walidacji, brakująca zmienna środowiskowa,
  nieprawidłowe `--out`, błąd z `validateFlows`, nieutworzony katalog wyników).
- `130` / `143` — przerwanie sygnałem `SIGINT` / `SIGTERM` (plik stanu sesji jest wtedy usuwany, chyba że `--keep-auth`).

Kod wyjścia ustawiany jest przez `process.exitCode` (proces kończy się naturalnie), więc ostatnia linia
`RESULT …` nie ginie przy przekierowaniu stdout.

### Wyjście na stdout

Jedna linia na zrzut, np.:

```
SHOT ok   programy mobile/light 1.4s  out\...\programy__mobile__light.png  console:2 net:0
SHOT ok   programy desktop/light 1.3s  out\...\programy__desktop__light.png  console:1 net:1  REDIRECT -> /logowanie
SHOT FAIL sprzedawcy mobile/dark 5.6s  out\...\sprzedawcy__mobile__dark.png  console:0 net:0  <komunikat>
```

`console:N` to błędy konsoli, `net:N` — nieudane żądania; opcjonalnie `pageerr:`, `dialogs:`, `warn:`
i `checks:<zaliczone>/<wszystkie>` (tylko gdy zrzut ma sprawdzenia, patrz „Sprawdzenia w trybie matrix”).
Na końcu: `RESULT ok|fail  shots 11/12  flows 0/0  report: <ścieżka>`.

## Scenariusz (JSON)

Każdy łańcuch może zawierać `${env:NAZWA}` — podstawiana jest wartość `process.env.NAZWA`; brak zmiennej
(lub pusta) to błąd scenariusza z samą nazwą zmiennej. **Haseł nie wpisuje się do plików scenariuszy.**
Podstawiona wartość krótsza niż 4 znaki to błąd scenariusza (kod 2: „za krótka do bezpiecznego maskowania”). Podstawione
wartości oraz `TYPESAFE_API_KEY` (jeśli ustawiony) są maskowane (`***`) w stdout, w raporcie, w komunikatach błędów
scenariusza i w stanie wysyłanym do modelu, także w formie `encodeURIComponent`, w formie zapisanej w JSON-ie i — gdy
różni się od surowej — w formie ze spłaszczonymi białymi znakami (`\s+` → spacja, bez brzegów; tekst ze strony bywa zwinięty).
`${env:…}` działa **wyłącznie w polach tekstowych** — liczby i wartości logiczne (`timeoutMs`, `width`,
`headless`, `fullPage` …) podaje się literalnie.

```json
{
  "baseUrl": "http://localhost:4300",
  "timeoutMs": 600000,
  "settleMs": 400,
  "browser": { "channel": "chrome", "headless": true },
  "login": {
    "url": "/logowanie",
    "fields": [
      { "label": "E-mail lub numer telefonu", "value": "${env:BC_LOGIN}" },
      { "target": { "label": "Hasło" }, "value": "${env:BC_PASSWORD}" }
    ],
    "submit": { "role": "button", "name": "Zaloguj się" },
    "successUrl": "**/panel/**",
    "viewport": "desktop"
  },
  "theme": {
    "toggle": { "role": "button", "name": "Przełącz motyw" },
    "toggleByViewport": { "mobile": [ { "role": "button", "name": "Menu użytkownika" }, { "role": "switch", "name": "Ciemny motyw" } ] },
    "darkClass": "app-dark",
    "settleMs": 900
  },
  "viewports": [ { "name": "mobile", "width": 360, "height": 530 }, { "name": "desktop", "width": 1280, "height": 720 } ],
  "themes": ["light", "dark"],
  "matrix": [
    { "name": "programy", "path": "/panel/programy", "waitFor": { "role": "heading", "name": "Programy", "exact": true },
      "fullPage": false, "timeoutMs": 15000, "steps": [] }
  ],
  "flows": []
}
```

Wartości domyślne: jak powyżej (`login.url`, `login.successUrl`, `login.viewport`, `theme.darkClass`,
`theme.settleMs`, `viewports`, `themes`, `timeoutMs`, `settleMs`, `browser`, `fullPage: false`, `steps: []`).

- **Wymagane:** `baseUrl`; gdy `matrix` niepuste — każda pozycja ma unikalne `name` (`[a-z0-9-]+`)
  i `path`. `login` jest opcjonalne (bez niego kontekst jest niezalogowany) — gdy jest, wykonuje się
  także przy `--only flows`. `theme` jest opcjonalne, ale wymagane, gdy `themes` zawiera `dark`.
- **Adresy:** `baseUrl` to wyłącznie `http(s)://host[:port]` bez ścieżki, zapytania i danych logowania
  (dopuszczalny końcowy `/`). `login.url`, `matrix[].path` i `flows[].startPath` zaczynają się od dokładnie
  jednego `/` (nie `//`), bez `\`, bez znaków sterujących (`U+0000–U+001F`, `U+007F`) i schematu. Każdy URL powstaje jako
  `new URL(path, baseUrl)` i musi zostać w originie `baseUrl` (inaczej błąd scenariusza).
- **Nazwy** viewportów, tras (`matrix[].name`) i przejść (`flows[].name`): `[a-z0-9-]+`, unikalne.
- **Ścisłe klucze:** nieznany klucz na najwyższym poziomie oraz w `browser`, `login`, `login.fields[]`,
  `theme`, `viewports[]`, `matrix[]` i `matrix[].steps[]` oraz w obiektach sprawdzeń (`targetSize`, `matrix[].network[]`,
  `expect`, `expect.measure[]`, `gapBelow`, `gapRight`, `keyboard`) to błąd (np. `matrix[0].fulPage: nieznany klucz`).
  Wyjątki: `flows` i `flowDefaults` — ich klucze sprawdza moduł flows (patrz niżej).
- `timeoutMs` (scenariusza i trasy) ≤ 2147483647.
- `login.fields[]`: `label` (skrót dla `target: { label }`) albo `target`, plus `value`.
- `theme.toggle` — jeden target albo lista targetów klikanych po kolei. `theme.toggleByViewport`
  (opcjonalne) nadpisuje go dla viewportu o danej nazwie — potrzebne, gdy przełącznik motywu na małym
  ekranie jest schowany w menu (w Zebrani na `mobile` to przełącznik „Ciemny motyw” w arkuszu
  „Menu użytkownika”).
- `flows` — tablica obiektów; CLI waliduje tylko pola nawigacji startowej: `name`, `startPath`, opcjonalne
  `viewport` (musi istnieć; bez pola — musi istnieć viewport `desktop`), `theme` (`light`|`dark`; `dark`
  wymaga sekcji `theme`), `waitFor` (Target) i `timeoutMs`. Resztę pól waliduje moduł flows (`validateFlows`).
- `flowDefaults` — obiekt wartości domyślnych dla wszystkich flows; obsługiwane klucze: `maxSteps`, `confidenceThreshold`,
  `maxOptions`, `forbidden`, `model` (znaczenie i zakresy jak w polach flow — [FLOWS.md](FLOWS.md); `forbidden` sumuje się
  z `forbidden` flow). Nieznany klucz albo wartość spoza zakresu to błąd (kod 2). `validateFlows` sprawdza `flowDefaults`
  i flows przed uruchomieniem przeglądarki, gdy `flows` jest niepuste, a `--only` ≠ `matrix`.

### Target (opis elementu)

Dokładnie jedna z form: `{ "role": "...", "name": "...", "exact": true|false }` (`name` niepusty), `{ "label" }`, `{ "text" }`
(oba z opcjonalnym `exact`), `{ "placeholder" }`, `{ "testId" }`, `{ "css" }`. `exact` domyślnie `false`.
Inna forma albo kilka naraz — błąd. W krokach i czekaniach używany jest zawsze `.first()`.

### Kroki trasy (`steps[]`)

`{ "action": "click|fill|press|wait", "target": Target, "value": "...", "ms": 500, "optional": false }`

- `click` — klik w `target`; `fill` — wpisanie `value` w `target`; `press` — klawisz `value` (np. `Escape`)
  wciśnięty na `target` (z `target`) albo na stronie (bez `target`); `wait` — z `target`: czekanie na
  widoczność, bez `target`: pauza `ms` (`target` i `ms` naraz to błąd walidacji).
- Limit czasu kroków `click`, `fill`, `press` (z `target`) i `wait` (z `target`) to `matrix[].timeoutMs`,
  a gdy go brak — 5000 ms.
- Po każdym kroku pauza `settleMs`. Błąd kroku `optional: true` trafia do `warnings`; błąd kroku bez
  `optional` oznacza zrzut `ok: false` (zrzut stanu i tak powstaje jako dowód).

## Jak narzędzie ustawia stan strony

- **Logowanie** odbywa się raz, w osobnym kontekście; zapisywane są wyłącznie ciasteczka
  (`<out>\.auth\storage-state.json`, usuwany w `finally`). Następne konteksty startują z tych ciasteczek.
  **Refresh token jest jednorazowy** (rotowany przy każdym odtworzeniu sesji), dlatego plik stanu jest
  odświeżany przed zamknięciem każdego kontekstu (`persistSession()`); bez tego drugi viewport byłby
  wylogowany. W stanie nie ma `localStorage`, więc motyw wybrany w jednym kontekście nie przecieka dalej.
- **Motyw ciemny** ustawiany jest wyłącznie kliknięciem przełącznika, odczekaniem `theme.settleMs`
  i **przeładowaniem strony**; dopiero potem powstaje zrzut. Przełącznik wybierany jest po **nazwie**
  viewportu (`toggleByViewport[<nazwa>]`, w przeciwnym razie `theme.toggle`), nie po rozmiarze okna. Dowód motywu (bez oglądania obrazu):
  `themeEvidence.darkClass` i `themeEvidence.bodyBackground` w raporcie.
- **Dialogi** (np. `beforeunload`) są akceptowane automatycznie i odnotowane w `dialogs`.
- **Przekierowanie** (np. do logowania przy braku sesji) nie jest błędem: `redirected: true`,
  linia `REDIRECT -> <pathname>`. Liczone tylko po udanej nawigacji (`goto` + `waitForReady`); przy błędzie
  nawigacji `redirected: false`.
- **Plik sesji** (`<out>\.auth\storage-state.json`): katalog `.auth` z trybem `0700`, plik `0600` (na Windows
  bity są w dużej mierze ignorowane). `SIGINT`/`SIGTERM` usuwają plik synchronicznie (chyba że `--keep-auth`)
  i kończą proces kodem 130/143.

## Raport (`<out>\report.json`)

```json
{ "startedAt": "...", "finishedAt": "...", "durationMs": 0, "baseUrl": "...", "ok": true, "aborted": null,
  "login": { "ok": true, "durationMs": 0, "error": null, "screenshot": null },
  "matrix": [ /* Shot */ ], "flows": [], "flowsSkipped": false }
```

- `ok` = logowanie ok (lub brak) ∧ każdy zrzut `ok` ∧ każdy flow `PASS` ∧ brak przerwania.
- `aborted`: `null`, `"TIMEOUT"`, `"BROWSER_LAUNCH_FAILED"` albo `"ERROR"` (z `error`).
- `login` jest `null`, gdy scenariusz nie ma sekcji `login`.
- `flowsSkipped: true`, gdy scenariusz ma `flows`, a `lib/flows.mjs` nie istnieje (to nie błąd). Istniejący,
  ale wadliwy moduł (błąd importu, brak `runFlow`) jest błędem — komunikat na stderr, kod 1.
- Shot: `{ route, path, viewport, theme, ok, file, href, redirected, durationMs, themeEvidence: { darkClass,
  bodyBackground }, consoleErrors, pageErrors, failedRequests: [{ url, status }], dialogs, warnings, checks, error? }`.
  `checks` to tablica pozycji sprawdzeń (pusta, gdy trasa ich nie zamawia) — opis w następnej sekcji.
  Plik zrzutu: `<out>\<route>__<viewport>__<theme>.png`.
- Błędy sieci liczone są tylko dla tego samego originu co `baseUrl`; `status: 0` oznacza `requestfailed`.
  Błędy konsoli i `pageerror` nie są filtrowane po originie. Zdarzenia zebrane między zrzutami
  (spóźnione odpowiedzi poprzedniej strony) są odrzucane przed rozpoczęciem nowego zrzutu.
- Raport nie zawiera wartości pól logowania ani podstawionych zmiennych środowiskowych. Wartości tekstowe obiektu raportu są
  redagowane rekurencyjnie PRZED `JSON.stringify` (plik zawsze jest poprawnym JSON-em). Kanały diagnostyczne są maskowane
  u źródła (sekrety **i** dane osobowe: e-maile, numery): `consoleErrors` i `pageErrors` najpierw maskowane, potem
  skracane do 300 znaków, `failedRequests[].url` przez `maskUrl` (adres rozebrany `new URL`; ścieżka, hash, nazwy i
  wartości zapytania dekodowane i maskowane osobno — wynik jest zdekodowanym tekstem do raportu, nie adresem do
  nawigacji), błąd logowania (`login.error`) jak tekst, a jego adres przez `maskUrl`. Żądania przerwane przez nawigację
  (`ERR_ABORTED`) nie trafiają do `failedRequests`. W trybie matrix tak samo: `href` zrzutu przez `maskUrl`, `warnings`
  i `error` przez maskowanie sekretów i danych osobowych (flaga `redirected` liczona wcześniej, z surowego adresu).

## Sprawdzenia w trybie matrix

Zrzut ekranu ocenia człowiek; sprawdzenia zamieniają część tej oceny w asercje: wymiary z makiety, widoczność
bez zasłonięcia, fokus po zmianie stanu, przebieg klawiaturą, rozmiar celów dotyku i ograniczenie ruchu. Atrapy
sieci wywołują stany błędu, zawieszenia i opóźnienia. Scenariusze bez poniższych kluczy działają jak dotąd
(w raporcie tylko pusta tablica `checks`). Tryb flows się nie zmienia.

```json
{
  "targetSize": { "min": 44, "viewports": ["mobile"], "exclude": [ { "css": "#mapa" } ] },
  "matrix": [
    { "name": "plik", "path": "/panel/plik", "waitFor": { "role": "heading", "name": "Plik" },
      "network": [ { "url": "**/api/plik/**", "respond": 503, "times": 1 } ],
      "motion": "reduce",
      "expect": {
        "focus": { "role": "button", "name": "Spróbuj ponownie" },
        "visible": [ { "role": "button", "name": "Spróbuj ponownie" }, { "text": "Nie udało się wczytać pliku" } ],
        "measure": [ { "target": { "role": "button", "name": "Spróbuj ponownie" }, "viewports": ["mobile"],
                       "height": 48, "left": 16, "right": 16, "tolerance": 1,
                       "gapBelow": { "to": { "text": "Pole wymagane" }, "px": 8 },
                       "style": { "outline-offset": "2px" } } ]
      },
      "keyboard": { "maxTabs": 60, "reverse": true, "settleMs": 150 } }
  ]
}
```

### Klucze

Najwyższy poziom:

- `targetSize` — `{ min, viewports, exclude? }`: `min` to liczba > 0 (px), `viewports` niepusta lista nazw viewportów,
  `exclude` niepusta lista Targetów (element wewnątrz któregokolwiek z nich albo nim będący jest pomijany).
  Sprawdzenie robi się w każdym zrzucie, którego viewport jest na liście.

Pozycja `matrix[]` (wszystkie klucze opcjonalne):

| Klucz        | Wartość                          | Znaczenie |
| ------------ | -------------------------------- | --------- |
| `network`    | niepusta tablica atrap           | Atrapy żądań przeglądarki. |
| `motion`     | tylko `"reduce"`                 | Emulacja `prefers-reduced-motion: reduce` i sprawdzenie animacji. |
| `expect`     | obiekt z `focus`, `visible`, `measure` (co najmniej jednym) | Asercje stanu po krokach. |
| `keyboard`   | `true` albo `{ maxTabs, reverse, settleMs }` | Przebieg klawiaturą (domyślnie 60, `false`, 150 ms; `maxTabs` 1–500). |
| `targetSize` | tylko `false`                    | Wyłącza dla tej trasy sprawdzenie z najwyższego poziomu. |

- **Atrapa `network[]`**: `url` (glob jak w `page.route`) i dokładnie jedno z `respond` (`"abort"`, `"hang"` albo kod
  HTTP 100–599) i `delayMs` (opóźnienie, potem żądanie idzie dalej); opcjonalnie `times` — po tylu żądaniach atrapa przestaje działać.
- **`expect.focus`** — jeden Target; `document.activeElement` musi być nim albo jego potomkiem i być widoczny.
- **`expect.visible`** — lista Targetów; każdy osobno musi być widoczny i niezasłonięty.
- **`expect.measure[]`** — `target`, opcjonalne `viewports` (bez nich pozycja dotyczy wszystkich; z listą bez bieżącego
  viewportu jest pomijana i nie trafia do raportu), `tolerance` (px, domyślnie 1) i co najmniej jedno z:
  `width`, `height` (rozmiar elementu), `top`, `left` (odległość od krawędzi okna), `right`, `bottom` (odległość od prawej
  i dolnej krawędzi okna; mogą być ujemne), `gapBelow` / `gapRight` (`{ "to": Target, "px": liczba }` — odstęp
  do górnej / lewej krawędzi elementu `to`) oraz `style` (`{ "właściwość CSS": "wartość wyliczona" }`, porównanie dokładne).

Algorytm „widoczny i niezasłonięty”: element ma niezerowy rozmiar, leży w całości w oknie (tolerancja 0,5 px) i
żaden z pięciu punktów (środek oraz punkty w 25% i 75% szerokości i wysokości) nie jest przykryty przez element
niezwiązany z nim (`document.elementFromPoint`). Element złamany na kilka linii (kilka prostokątów `getClientRects()`)
jest sprawdzany fragment po fragmencie: każdy musi leżeć w oknie i każdy jest próbkowany pięcioma punktami. Brzegi
i narożniki nie są próbkowane — zaokrąglony róg przepuszcza trafienie do elementu pod spodem, a pudełka sąsiednich
linków bywają większe niż tekst — więc przykrycie samego brzegu nie jest zgłaszane. Tak samo ocenia się fokus
w przebiegu klawiaturą.

### Kolejność w zrzucie

nawigacja → `waitForReady` → motyw (może przeładować stronę) → [gdy `network`: instalacja atrap → `page.reload()` →
`waitForReady`] → kroki → sprawdzenia `expect` i `motion` → zrzut ekranu → `targetSize` → `keyboard` (oba przewijają
stronę albo zmieniają fokus, dlatego idą po zrzucie). Atrapy i emulacja ruchu są zdejmowane po zrzucie, także po błędzie. Przeładowanie
po instalacji atrap sprawia, że przeładowanie przy zmianie motywu nie zużywa `times`. Gdy nawigacja albo krok bez
`optional` się nie powiódł, sprawdzeń nie wykonuje się (zrzut i tak jest `FAIL`). Gdy atrapa zawiesza żądanie, a trasa
nie ma `waitFor`, `waitForReady` czeka na bezczynność sieci do 10 s — dla takich tras podaj `waitFor`.

### Pole `checks` w raporcie

```json
"checks": [
  { "kind": "focus", "subject": "role=button name=\"Zapisz\"", "ok": false, "problems": ["fokus na body"] },
  { "kind": "keyboard", "subject": "Tab + Shift+Tab", "ok": true, "problems": [], "stops": 12 }
]
```

- `kind`: `focus`, `visible`, `measure`, `keyboard`, `targetSize`, `motion`. Pozycje: `focus` — jedna; `visible` — jedna na
  Target; `measure` — jedna na pozycję (wszystkie jej wielkości razem); `keyboard`, `targetSize`, `motion` — po jednej.
  `subject` dla Targetu to jego opis (jak w komunikatach kroków). `problems` jest puste przy `ok: true`.
- `keyboard` ma dodatkowo `stops` — liczbę różnych elementów w przebiegu w przód. Przebieg bez pełnego obiegu
  (`maxTabs` wyczerpane) to ostrzeżenie w `warnings` zrzutu, nie błąd.
- `subject` i `problems` są maskowane jak inne teksty raportu.
- Pozycja z `ok: false` oznacza zrzut `ok: false`; gdy nie było wcześniejszego błędu, `error` to
  `checks failed: <N> (<kind> <subject>: <pierwszy problem>)`. Kod wyjścia 1; błąd walidacji nowych kluczy to kod 2.
- W stdout linia zrzutu dostaje ` checks:<zaliczone>/<wszystkie>` (po `warn:`, przed `REDIRECT`).

### Przebieg klawiaturą (`keyboard`)

Zakres: ostatnie widoczne okno `[role="dialog"][aria-modal="true"], dialog[open]`; bez niego cała strona. Do `maxTabs`
razy `Tab` (po każdym pauza `settleMs`). Problemem jest: fokus, który wyszedł z okna dialogowego (na `body`) albo
trafił na element poza nim, oraz fokus na elemencie, który nie jest widoczny i niezasłonięty (np. pod przyklejonym
nagłówkiem). Przebieg kończy się po pełnym obiegu (powrót do już odwiedzonego elementu) albo po dwóch granicach
strony z rzędu. Z `reverse: true` następuje drugi przebieg `Shift+Tab`.

### `targetSize` i `motion`

- `targetSize` (po zrzucie, przed `keyboard`): widoczne elementy interaktywne (odnośniki z `href`, przyciski, pola, `summary`, role `button`/`link`/`tab`/…
  i `tabindex` ≠ -1) o prostokącie mniejszym niż `min` px (tolerancja 0,5 px, każda oś osobno). Pomijane: elementy o boku ≤ 1 px (np. ukryte odnośniki
  „przejdź do treści”), wyłączone (`disabled`, `aria-disabled="true"`), odnośniki `display: inline` (wyjątek WCAG 2.5.8)
  i objęte `exclude`. Raport podaje najwyżej 20 problemów, resztę jako „… i jeszcze N”.
  Pole wewnątrz `<label>` mierzone jest razem z etykietą, bo kliknięcie w etykietę też je przełącza.
  Element z za małym prostokątem dostaje drugą szansę przez trafianie w punkt, bo pole klikalne bywa powiększone
  pseudo-elementem (np. `::after { inset: -6px }`): element jest przewijany na środek okna i sprawdzane są punkty oddalone
  od środka o `min/2 − 1` px w osi, w której prostokąt jest za mały (lewo i prawo albo góra i dół); wszystkie muszą trafiać w
  element lub jego potomka. Po sprawdzeniu przewinięcie okna wraca do poprzedniego (przewinięcie wewnętrznych kontenerów nie).
  Problem podaje wymiary prostokąta z dopiskiem „pole klikalne mniejsze niż <min> px”.
- `motion`: przy emulowanym `prefers-reduced-motion: reduce` każda trwająca animacja lub przejście dłuższe niż 200 ms
  (także nieskończone) jest problemem.

### Ograniczenia sprawdzeń

- Atrapy sieci działają tylko dla żądań przeglądarki; żądań wykonanych przez serwer przy SSR nie przechwytują.
- Sprawdzenia są oceniane raz, po krokach i ich pauzach `settleMs`; stan zależny od czasu (wolna animacja, opóźniona
  odpowiedź) wymaga kroku `wait`.
- `elementFromPoint` pomija nakładki z `pointer-events: none`, więc takie przykrycie nie jest wykrywane.
- Odnośniki `display: inline` są zwolnione z `targetSize`.
- Krok `optional` czeka pełny `timeoutMs` trasy (domyślnie 5 s), zanim trafi do `warnings`. Krok na element, którego często
  nie ma (np. zamknięta już karta cookies), kosztuje więc tyle czasu w każdym zrzucie; dla takich tras ustaw krótki `timeoutMs`.
- Próg animacji w `motion` to 200 ms. Elementy ukryte przez `display: none` albo `visibility: hidden` nie są liczone
  w `targetSize` ani w zakresie okna dialogowego.

### Testy narzędzia

`npm test` uruchamia testy kontraktu z `tests/`: każdy plik serwuje lokalnie strony z `tests/fixtures/` i wywołuje
`browser-check.mjs` jak użytkownik. Zmiana sprawdzenia wymaga strony testowej, na której stary kod daje zły wynik.

## Ograniczenia

- Tylko Chrome (kanał `chrome`); brak pobierania przeglądarek.
- Zrzuty to dowód wizualny — ocenia je człowiek/architekt; bez kluczy sprawdzeń narzędzie sprawdza tylko wymiary okna,
  dowód motywu, adres końcowy i błędy konsoli/sieci. Kontrastu WCAG nie mierzy.
- Trasy `/panel/**` są renderowane na serwerze i hydratowane; `settleMs`/`waitFor` mają dać
  hydratacji czas, ale wolne środowisko może wymagać większych wartości.
- Logowanie: pięć nieudanych prób blokuje konto demo — narzędzie powtarza próbę najwyżej raz, i tylko
  gdy po pierwszej nie było widocznego `[role="alert"]`. Do testu negatywnego używaj nieistniejącego konta.
- Jedna karta na kontekst; narzędzie nie uruchamia nic równolegle w jednym kontekście.
- Globalny limit czasu `timeoutMs` zamyka przeglądarkę, więc w toku zrzut kończy się błędem
  `... has been closed`; raport z dotychczasowymi wynikami jest zapisywany.

## Tryb flows

Przejścia (flows) wykonuje osobny moduł `lib/flows.mjs`; jego opis i format scenariuszy — [FLOWS.md](FLOWS.md).

Kontrakt CLI ↔ moduł:

- `validateFlows(scenario)` (opcjonalny, może być asynchroniczny) — wołany po wczytaniu scenariusza, **przed**
  uruchomieniem przeglądarki i logowaniem, gdy `flows` jest niepuste, a `--only` ≠ `matrix`. Rzucony
  `ScenarioError` (z `lib/scenario.mjs`) kończy przebieg kodem 2 (komunikat na stderr, po maskowaniu sekretów).
- `runFlow({ page, flow, scenario, outDir, log, collector })` → obiekt wyniku z `name` i `status`
  (`PASS` liczy się jako sukces). `page` jest już na `flow.startPath`, gotowa (`waitFor`) i w motywie `flow.theme`.
- `collector.drain()` → `{ consoleErrors, pageErrors, failedRequests, dialogs }` i czyści bufor. CLI woła
  `drain()` tuż przed `runFlow` (zdarzenia z nawigacji harnessu są odrzucane) i zaraz po nim; niepuste
  `consoleErrors` / `pageErrors` / `failedRequests` z drugiego wywołania są dopisywane do wyniku flow.
