# Changelog — QA Sphere Test Generator

- **1.20** — skill poza domyślnym przebiegiem (2026-12-22, decyzja właściciela): tester nie korzysta z QA Sphere;
  uruchamiany tylko na wyraźne polecenie, a Faza 6 procedur ADO daje testerowi listę „Co sprawdzić”.
- **1.19** — klauzula stopu z progiem w szablonach briefów (2026-12-22, routing globalny „Kontrakt briefu”, próba
  S1): generator zatrzymuje się, gdy błąd zmienia wynik, a drobną nieścisłość poprawia i opisuje; recenzent zgłasza
  błędne założenie jako znalezisko i sprawdza dalej.
- **1.18** — konto Gemini B wróciło (2026-12-02), ale ma wyłącznie Hydrogen: recenzja pliku Muse
  Neonem idzie dalej bez parametru konta na konto A (wrapper kieruje tam Neona sam); przy blokadzie A
  Sol `high` (`-Engine codex -Access read`).
- **1.17** — jedno konto Gemini, jedna pula (2026-12-02): przy blokadzie Gemini plik Muse recenzuje
  Sol `high` (`-Engine codex -Access read`); recenzja krzyżowa innej rodziny bez zmian.
- **1.16** — jedno konto Gemini (2026-12-02): konta B i C utracone, recenzja Gemini pliku Muse idzie
  na jedyne konto (Gemini 4 Neon `-Access read`), bez `-GeminiHost` i `-GeminiPowod`.
- **1.15** — pomiary MPL seq 170 i 84 (2026-12-01): `lint` zgłasza goły adres ze znakiem spoza ASCII
  (serwer wciąga go do linku); `verify` pomija kolejność `requirements` i `links` oraz `\_`; adresy w treści
  przypadków pisze się w kodzie, nie w `»…«`.
- **1.14** — recenzja Gemini pliku Muse domyślnie na koncie B (2026-11-02): wrapper sam wybiera konto B dla
  `-Access read` i tłumaczy ścieżki Windows briefu; konto A tylko z `-GeminiPowod` (routing globalny, wiersz Gemini).
- **1.13** — drugie konto Gemini (B, WSL, tylko odczyt): autor Gemini = konto A, recenzja Gemini najpierw na B
  (2026-11-02).
- **1.12** — **Muse w tej roli zawsze Spark 1.3 `max`, także w funkcji high-stakes** (2026-10-25, routing globalny
  reguła 8): cennik nie daje Wonderowi trybu contributor (0,20 / 4,00 / 20,00 $ za 1M tokenów wobec 0,002 / 0,10 /
  0,20 $ Sparka contributor), a 21 przebiegów Wondera Full wyczerpało tydzień puli — Wonder zostaje tylko dla wyjątku
  CZERWONEGO i recenzji plików niezmiennika. Recenzja krzyżowa Muse ↔ Gemini bez zmian.
- **1.11** — **autor i recenzent Muse wg archetypu** (2026-10-20, routing globalny reguła 8): plik podglądu pisze
  Muse Spark 1.3 `max`, a w funkcji high-stakes Muse Wonder `max`; tę samą parę dostaje Muse jako recenzent pliku
  Gemini. Wonder Full `max` w tej roli wyczerpał tygodniową pulę Muse w ~25 h (przebiegi QA Sphere były
  największe: 7–25 mln tokenów odczytu kontekstu na przebieg). Recenzja krzyżowa Muse ↔ Gemini bez zmian.
- **1.10** — **katalog roboczy w `D:\projects\DTCode\_robocze\<nr>-qasphere\` i sprzątanie w Kroku 7** (2026-10-19):
  dotychczasowe `D:\projects\DTCode\_qasphere-<nr>\` nie miały kroku usunięcia i zostawały na zawsze (24 foldery
  w korzeniu `D:\projects\DTCode`, wszystkie usunięte 2026-10-19). Zadania przerwane przed Krokiem 7 sprząta hook
  sesji po 14 dniach bez zmian (plik `.zachowaj` w korzeniu folderu go wyłącza).
- **1.9** — **klucz API usunięty z transportu REST** (2026-10-15, PBI #2694): plik leży w publicznym repozytorium,
  więc jawny klucz był wystawiony w sieci. Transport REST bierze klucz ze zmiennej `QASPHERE_API_KEY` (tak jak `qas.py`);
  bez niej transport REST jest niedostępny — zgłoś to, nie szukaj klucza w innych plikach. Stary klucz wymaga rotacji
  w QA Sphere (historia gita go zachowuje).
- **1.8** — autor pliku podglądu: Muse Wonder Full `max` (`muse-wonder-full-1.0-contributor`) zamiast Sparka 1.3
  `max` (2026-10-14, routing globalny reguła 8: nowy domyślny model linii Muse, Terminal-Bench 4.0 0,571 wobec
  0,333 przy tej samej liczbie tokenów wyjścia). Recenzja krzyżowa: plik Muse ↔ Gemini, bez zmian w procedurze.
- **1.7** — **przegląd istniejących przypadków i oznaczenie `[Removed]`** (Krok 2b, decyzja właściciela 2026-10-13): zestaw nie
  zaczyna od zera — każdy przypadek z zakresu przeglądu (`qas.py context --review-folder`, pełna treść
  w `existing[]`) dostaje werdykt `keep` / `update` / `retire` w `review[]`, a nowe przypadki pokrywają tylko luki.
  **API QA Sphere nie usuwa ani nie przenosi przypadków** (zmierzone 2026-10-13: REST `PATCH` z `folderId` zwraca
  200 i ignoruje pole, MCP `update_test_case` nie ma `folderId`), więc `qas.py retire` oznacza wycofany przypadek
  tagiem `[Removed]` i prefiksem tytułu `[Removed] ` (decyzja właściciela 2026-10-13, bez folderu „Kosz”) —
  usuwa go, jeśli trzeba, człowiek w UI. Kolejność zapisu: `folders` → `push` → `update` → `retire`, potem jedno
  pełne `verify` (pośrednio tylko `verify --only`).
- **1.6** — autor pliku podglądu: Spark `max` zamiast `xhigh` (2026-10-12, routing globalny reguła 8:
  pula Sparka nie dobija do limitów, `max` ma 2× wyższy Terminal-Bench 4.0 za ~17 % więcej tokenów).
- **1.5** — **podział pracy w Claude Code** (sekcja „Podział pracy” pod Krokiem 0): sesja architekta nie pisze
  ani nie przepisuje treści przypadków i nie woła `create_test_case` / `update_test_case` — przypadki pisze Spark
  `xhigh` do pliku podglądu, recenzuje inna rodzina modeli, a wysyła, poprawia i weryfikuje trwały skrypt
  **`scripts/qas.py`** (JSON-RPC z pliku; podkomendy `context`, `lint`, `table`, `folders`, `push`, `update`,
  `verify`). Powód (2026-09-27…29): sesja Opusa sama zrobiła 13 × `create_test_case` i napisała ~178 kB plików QAS,
  a skrypty wysyłki powstawały od nowa w każdej sesji i ginęły ze scratchpadem. Plik podglądu dostał wariant
  wielofolderowy (`folders[]` + `folderKey`) i `updates[]` na poprawki istniejących przypadków.
- **1.4** — dwie pułapki zmierzone przy pushu PBI #2273 (2026-09-23, `ZEB/751–765` + aktualizacje 525, 693, 709,
  729, 749): **blok ```` ``` ```` wewnątrz listy numerowanej ją rozbija** (dalsze pozycje wypadają z `<ol>`, kolejna
  lista startuje od „1.") — skrypty idą pod listę, podpisane, a pozycje listy się do nich odwołują (recepta w 4c);
  **`update_test_case` odrzuca kroki skopiowane z odczytu** (`unexpected additional properties ["type" "version" "id"
  "isLatest"]`) — przed aktualizacją przytnij kroki i precondition do pól wejściowych (Krok 6.4).
- **1.3** — transport przeniesiony z `curl`+REST na **serwer MCP `qasphere`** (QA Sphere 26W36
  „Osnova"). Kroki 1, 4, 6 i ściąga mówią intencjami narzędzi MCP; nowy **Krok 0** wybiera
  transport, a REST zostaje jako **transport zapasowy** dla środowisk bez MCP. Treść przez MCP
  w **Markdown** (domyślny format serwera) z receptą na łamanie linii; `list_custom_fields`
  przed tworzeniem zamiast „spróbuj, po 400 ponów bez"; paginacja `list_folders` (max 100/stronę);
  `requirements` z linkiem do PBI w Azure DevOps i `links` do makiet Figmy; `data` w krokach;
  Krok 5 = plik JSON z payloadami (generowanie tekstu oddzielone od pushu).
  **Pomiary 2026-09-22 na `ZEB/612`** (odwracalne, przywrócone i zweryfikowane): diakrytyki
  `żółć ąćęłńóśźż — „"` przeżywają round-trip **przez MCP i przez REST** — ustalenie z 2026-09-06
  o „niszczeniu znaków przez serwer" było błędem klienta (literał w powłoce Windows) albo zostało
  naprawione w 26W36; reguła „ASCII-only" **przestaje obowiązywać**. Markdown→HTML: `**`→`<strong>`,
  `1.`→`<ol>`, ```` ``` ````→`<pre><code>`, gołe adresy autolinkują się aż do białego znaku (znak spoza ASCII tuż po adresie trafia do linku — adresy pisz w kodzie); pojedynczy `\n` = nowy
  akapit, pusta linia = pusty `<p></p>`, po ostatniej pozycji listy pusta linia jest **konieczna**.
  REST **nie** konwertuje Markdown (zapisuje dosłownie) — na REST treść nadal w HTML. Nadal **brak
  narzędzia delete**. `update_test_case` podbija `version` i nadaje krokom nowe `id`.
  Doszedł **Krok 4d — załącznik dla testera** (np. skrypt SQL): upload bajtów przez REST `POST /file`,
  referencja przez MCP w `steps[].data[].file` — zmierzone, z pułapką `fileName`/`mimeType`/`size`
  dokładanych ręcznie i zapisywanych bez weryfikacji. W ściądze: czego MCP nie ma wobec publicznego
  API (pliki, audit-logs, test plany, klon runu) i sztuczka `.md` na dokumentacji.
- **1.2** — foldery **zawsze** zagnieżdżane w folderze-korzeniu projektu (nigdy na najwyższym poziomie obok niego); doprecyzowanie budowy `path` i przykładu `folder/bulk`.
- **1.1** — loader pobierający kanoniczną wersję skilla z GitHuba (raw URL); logika trzymana wyłącznie w repo `DTCodePL/Claude_Skills`.
- **1.0** — pierwsza wersja: mapowanie repo→projekt, generowanie happy+negative z dążeniem do 100% pokrycia, standalone PL test casy, tworzenie przez REST API QA Sphere (foldery bulk-upsert, pole `automation`).
