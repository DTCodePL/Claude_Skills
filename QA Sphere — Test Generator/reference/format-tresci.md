# Krok 4c–4d — Payload, recepta Markdown, załączniki

## 4c. Payload `create_test_case`

| Pole            | Wartość                                                                                                                                                                                                                 |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `projectCode`   | `PROJECT`                                                                                                                                                                                                              |
| `folderId`      | liść z `upsert_folders`                                                                                                                                                                                                |
| `type`          | `"standalone"`                                                                                                                                                                                                         |
| `title`         | 1–511 znaków                                                                                                                                                                                                           |
| `priority`      | `"high"` \| `"medium"` \| `"low"`                                                                                                                                                                                      |
| `precondition`  | `{ "text": "<Markdown>" }`                                                                                                                                                                                             |
| `steps`         | `[{ "description": "<Markdown>", "expected": "<Markdown>", "data"?: [...] }]` — `data` (max 20) na konkretne dane testowe: `{type:"text", label, text, format:"plaintext"\|"json"\|"sql"\|...}` albo `{type:"link", label, url}` |
| `tags`          | tytuły tagów: kategoria (`happy-path`, `negatywny`, `walidacja`, `a11y`, `motyw`, `i18n`) + nazwa feature'a                                                                                                            |
| `requirements`  | **gdy zadanie ma numer w Azure DevOps**: `[{ "text": "PBI #<nr> — <tytuł work itemu>", "url": "https://dev.azure.com/<org>/<projekt>/_workitems/edit/<nr>" }]` — ten sam wpis we wszystkich test case'ach zestawu    |
| `links`         | makiety: `[{ "text": "Figma — <nazwa ekranu>", "url": "<link do node'a>" }]` (opcjonalnie)                                                                                                                              |
| `customFields`  | wg 4a — `{"automation": {"value": "Planned"}}` albo pole pominięte                                                                                                                                                      |
| `richTextFormat`| **pomijaj** (= Markdown). `"html"` tylko przy round-tripie treści odczytanej z `richTextFormat: "html"`                                                                                                                 |

**Recepta Markdown (zmierzona 2026-09-22 — serwer nie jest CommonMarkiem):**

- Akapity i bloki oddzielaj **pojedynczym `\n`** — każdy `\n` to nowy `<p>`. **Pusta linia (`\n\n`) daje pusty akapit `<p></p>`** (zbędny odstęp w podglądzie) — nie używaj jej między akapitami.
- Listy: `1.` / `-` w kolejnych liniach. **Po ostatniej pozycji listy pusta linia jest konieczna** — bez niej następny akapit wkleja się do ostatniego `<li>` jako `<br>`. Przed listą pojedynczy `\n` wystarcza.
- Wyróżnienia: `**pogrubienie**` → `<strong>`, `*kursywa*` → `<em>`, `` `kod` `` → `<code>`, blok ```` ``` ```` (pojedynczy `\n` przed i po) → `<pre><code>` — to odpowiednik `<pre>` z formatu HTML na dane wieloliniowe (JSON, SQL). Goły adres autolinkuje się aż do białego znaku, więc znak spoza ASCII tuż po nim (np. `«`, `”`) trafia do linku i psuje adres (zmierzone 2026-12-01, MPL seq 170); adres, który tester wpisuje albo porównuje, pisz w kodzie (`` `https://…` ``), nie w cudzysłowach `»…«`; `qas.py lint` zgłasza taki adres jako błąd.
- **Blok ```` ``` ```` nie może stać wewnątrz listy numerowanej** (zmierzone 2026-09-23 na `ZEB/765`): blok zaraz po pozycji listy zamyka `<ol>`, następna pozycja renderuje się jako zwykły akapit „3. …", a jeszcze następna jako nowa lista od „1.". Skrypty i dane wieloliniowe dawaj **pod listą** (pusta linia po ostatniej pozycji), podpisane — np. „Skrypt **A** — odczyt kodu:" i blok — a w pozycjach listy odwołuj się do nich po podpisie („odczytaj skryptem **A** (poniżej)"). W krokach zamiast bloków używaj `data` z `format`. Kontrola po utworzeniu: `get_test_case(richTextFormat: "html")` — precondition ma **jedną** `<ol>` z kompletem `<li>`.
- `„"`, `—`, `…` i ogonki przechodzą; `"` wraca w odczycie HTML jako `&#34;` — nieszkodliwe.
- Podkreślnik poza kodem wraca w odczycie jako `\_` (wyświetla się bez zmian); wartości techniczne z `_` (klucze, identyfikatory, `pl_PL`) i tak pisz w kodzie.

Przykład jednego payloadu (Markdown):

```json
{
  "projectCode": "ZEB",
  "folderId": 74,
  "type": "standalone",
  "title": "Właściciel powinien zobaczyć błąd, gdy poda NIP o niepoprawnej długości",
  "priority": "high",
  "precondition": {
    "text": "Środowisko: https://pre.zebrani.pl (pre-prod), Chrome, okno 1280×720, motyw jasny, język polski.\nKonto: `wlasciciel.demo@zebrani.pl` / hasło `Zebrani-Wlasciciel2!` — właściciel z profilem firmowym.\nPrzed testem:\n1. Zaloguj się na /logowanie.\n2. Otwórz *Ustawienia → Dane firmy*.\n\nPole NIP jest puste."
  },
  "steps": [
    {
      "description": "W polu **NIP** wpisz wartość z danych kroku (9 znaków zamiast 10).",
      "expected": "Pole NIP zostaje oznaczone jako błędne.",
      "data": [{ "type": "text", "label": "NIP", "text": "123-456-78", "format": "plaintext" }]
    },
    {
      "description": "Kliknij przycisk **Zapisz**.",
      "expected": "Formularz nie zostaje wysłany, pod polem NIP pojawia się komunikat: *Nieprawidłowy NIP*."
    }
  ],
  "tags": ["walidacja", "dane-firmy"],
  "requirements": [
    { "text": "PBI #1574 — Klienci właściciela: lista z filtrami", "url": "https://dev.azure.com/DTCode/Zebrani.pl/_workitems/edit/1574" }
  ],
  "customFields": { "automation": { "value": "Planned" } }
}
```

## 4d. Załącznik dla testera (np. skrypt SQL) — combo MCP + REST

Testy Zebrani regularnie wymagają przygotowania danych w bazie (`UPDATE dbo.ReceiptCodes SET RedeemedAt…`, `StaffAssignments.LastLoginAt`). Dwie drogi, w tej kolejności:

1. **Krótki fragment (do kilkunastu linii) — bez pliku.** Wstaw go jako dane kroku: `data: [{type: "text", label: "Skrypt SQL", text: "UPDATE …", format: "sql"}]`. Tester kopiuje wprost z kroku, nic nie pobiera. **To jest domyślne rozwiązanie** — sięgaj po plik dopiero, gdy skrypt jest realnie długi albo ma być uruchomiony jako całość.
2. **Prawdziwy plik — upload przez REST, wpięcie przez MCP.** **MCP nie umie wgrywać plików** (schemat mówi wprost „Files cannot be uploaded through MCP"), więc bajty idą przez REST, a referencja przez MCP:

   ```bash
   curl -s -H "Authorization: ApiKey $API_KEY" -F 'file=@"dane-testowe.sql"' \
     "$BASE_URL/file"
   # → 201 {"id":"1CfJ…","stableUrl":"/api/file/1CfJ…","url":"https://dtcode.eu1.qasphere.com/api/file/1CfJ…"}
   ```

   ```jsonc
   // …następnie w create_test_case / update_test_case, w kroku, który tego wymaga:
   "data": [{
     "type": "file",
     "label": "Skrypt SQL — przygotowanie danych",
     "file": {
       "id": "1CfJ…", "fileName": "dane-testowe.sql",
       "mimeType": "application/sql", "size": 219,
       "stableUrl": "/api/file/1CfJ…",
       "url": "https://dtcode.eu1.qasphere.com/api/file/1CfJ…"
     }
   }]
   ```

   Pułapki zmierzone 2026-09-22 (upload + round-trip na `ZEB/612`, przywrócone):

   - **Upload zwraca tylko `id`, `stableUrl`, `url`** — a MCP **wymaga** dodatkowo `fileName`, `mimeType` i `size`. Dokładasz je sam i serwer **zapisuje je bez weryfikacji** (nie ma ich z czym porównać). `size` licz z pliku na dysku, `fileName` bierz dosłownie — zmyślone wartości zobaczy tester.
   - **Zadeklarowany `mimeType` nie steruje serwowaniem** — plik `.sql` opisany jako `application/sql` wraca z `Content-Type: text/plain; charset=utf-8`. To metadana do wyświetlenia, nie kontrakt.
   - **Pobranie wymaga uwierzytelnienia** — bez klucza/sesji adres pliku zwraca **401**. Tester musi być zalogowany w QA Sphere; linku nie da się wkleić na zewnątrz. Treść wraca bajt w bajt, polskie znaki włącznie.
   - **Pole `files` na poziomie test case'a istnieje w API, ale MCP go nie wystawia** (`create_test_case`/`update_test_case` nie mają takiego argumentu). Przez MCP jedyną drogą są **dane kroku**; załącznik ogólny test case'a to terytorium REST.
   - Limity: 50 MiB na plik (`POST /file`), wsad wieloplikowy `POST /file/batch` — do 100 plików, 500 MiB na żądanie.
   - **Plik po wgraniu zostaje** — MCP nie ma narzędzia kasującego pliki. Wgrywaj dopiero po akceptacji podglądu (Krok 5), nie „na próbę".
