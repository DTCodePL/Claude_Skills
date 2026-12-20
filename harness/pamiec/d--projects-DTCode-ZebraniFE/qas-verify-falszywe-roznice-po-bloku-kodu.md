---
name: qas-verify-falszywe-roznice-po-bloku-kodu
description: "qas.py verify zgłasza „live: (puste)” dla akapitu po bloku kodu i różnicę dla gołego URL — serwer ma treść; sprawdzaj get_test_case"
metadata:
  node_type: memory
  type: reference
  originSessionId: 1c55b6f3-d923-44d6-bb4e-425ff4eadc67
  modified: 2026-11-02T01:25:25.216Z
---

`qas.py verify` (skill qasphere-test-generator v1.5) zgłosił 2026-09-30 (Bug #2623, ZEB seq 1208) różnice, których nie ma na serwerze:

- akapit **po zamkniętym bloku ``` ** w `steps[].description` → `live:` puste. `get_test_case` (markdown i html) pokazuje ten akapit w całości;
- goły URL w `precondition` → serwer zwraca go jako autolink `[url](url)`.

- podkreślnik w zwykłym tekście → serwer eksportuje go jako `\_` (np. `PAST\_DUE`, `SEAT\_REDUCTION`) — potwierdzone 2026-10-05, PBI #1603, seq 1544–1578.
- lista numerowana z ≥ 10 punktami → eksport Markdown dopełnia numer zerem (`live: 01. …` wobec `plik: 1. …`) — potwierdzone 2026-10-15, PBI #2694, seq 1632 i 1637 (HTML `<ol>` zgodny z plikiem).

Pierwszy pomiar autolinku (2026-09-30, Bug #2467, ZEB-1200…1207): 9 różnic, wszystkie autolinkami. Dwie drobne właściwości `verify` z tego pomiaru:
- exit bywa 1 przy `--only` i 0 przy pełnym przebiegu, więc kod wyjścia nie rozstrzyga;
- wyświetlane linie `plik:`/`live:` są ucinane „…”, więc porównanie z wyjścia bywa nierozstrzygające — ucięte linie dociągnij `get_test_case` (MCP) i porównaj pełny tekst;
- URL w `steps[].data[].text` (plaintext) się nie autolinkuje, tylko w polach Markdown (`precondition`, `steps[].description`).

2026-10-05: przy 35 przypadkach `verify` zgłosił różnicę w KAŻDYM (gołe URL w warunku wstępnym). Doraźny skrypt `verify_normalized.py` (import `qas.py`, normalizacja `[url](url)`→url i `\_`→`_`, potem `compare_case`) dał 0 realnych różnic; pozostałe 2 (akapit po bloku kodu w 1060/1061) rozstrzygnął odczyt `get_test_case` w markdown i html. **Skrypt już nie istnieje** — leżał w `_qasphere-1603`, usuniętym przy sprzątaniu 2026-10-19; `norm_text` w `qas.py` nadal tych dwóch normalizacji nie ma (sprawdzone tego dnia). Odtwórz go z opisu albo — lepiej — dopisz obie normalizacje (i zero wiodące w numeracji) do `norm_text`.

2026-10-21 (PBI #2210, seq 1743–1775): te same fałszywe różnice (autolink w 33 przypadkach, `\_` w C5) plus **kolejność `requirements`** — serwer zwraca te same pozycje w innej kolejności (update 1375). Doraźny `verify_norm.py` w scratchpadzie sesji (import `qas.py` przez `importlib`, podmiana `norm_text`, pełne `_short`) dał 0 realnych różnic. Tego dnia też `retire` padał na „odczyt niepełny”, bo `get_test_case` **pomija klucz `tags`** (oraz `requirements`/`links`), gdy są puste — poprawione w `_retire_live_case` (`live.get("tags", [])`), niescommitowane w `Claude_Skills` do decyzji właściciela.

2026-10-22 (PBI #2148, seq 1853–1888): to samo — autolink, `\_` i akapit po bloku kodu. `verify` pokazuje tylko pierwszą różniącą się linię pola, więc pełne porównanie wymaga własnej normalizacji. Odczyt kontrolny przez MCP: `get_test_case` przyjmuje `tcase` jako **ciąg** z samym numerem seq (`"1884"`). Liczba całkowita nie przechodzi walidacji, a `"ZEB-1884"` zwraca 404.

2026-10-26 (Bug #2826, seq 1987–2014): znowu `_` → `\_` w 3 z 28 przypadków (PIN_A/PIN_B). Doraźny `verify_norm.py` w scratchpadzie (importlib, `norm_text` z podmianą `\_`→`_`, potem `cmd_verify` z `only`) — 0 realnych różnic. `norm_text` w `qas.py` nadal bez tej normalizacji.

2026-10-26 (Bug #2840, seq 2015–2037 + 41 `update`): pełny `verify` zgłosił 39 różnic, wszystkie fałszywe. Były to:
- autolink;
- `\_`;
- kolejność `requirements`;
- pusta linia za otwierającym i przed zamykającym ``` w `precondition`; język bloku kodu znika w eksporcie.

Odczyt kontrolny `get_test_case` 596 potwierdził, że treść na serwerze jest kompletna. Skrypt doraźny `verify_norm2.py` przechodzi `qas.py` przez `importlib` i podmienia w nim dwie funkcje:
- **`norm_text`** — zamienia `[url](url)` na url i `\_` na `_`, a pustą linię za otwarciem i przed zamknięciem ``` zwija do jednej;
- **`compare_case`** — sortuje `requirements` i `links` po (`url`, `text`) po obu stronach.

Potem woła `cmd_verify`. Wynik: 0 różnic na 64 przypadkach.

Plik `verify_norm2.py` leżał w scratchpadzie sesji, więc zniknie. Odtwórz go z tego opisu. Uruchomienie: `python -I verify_norm2.py "<ścieżka qas.py>" <plik podglądu>`. Na Windows dodaj `sys.stdout.reconfigure(encoding="utf-8")`, bo `-I` pomija `PYTHONIOENCODING` i `print` pada na cp1250.

2026-10-27 (Bug #2442, seq 2038–2051 + 4 `update`): surowe `verify` — 18 różnic na 20 pozycjach; odtworzony `verify_norm2.py` (dodatkowo zero wiodące w numeracji) zostawił 8, wszystkie „akapit za blokiem kodu → live puste”; odczyt `get_test_case` w `html` (2042, 1210) pokazał akapit w całości. Format HTML rozstrzyga szybciej niż markdown.

2026-10-27 (Bug #2849, seq 2052–2060): zamiast łatać `norm_text` — pełne porównanie przez odczyt **HTML** (`verify_html.py` w scratchpadzie, zniknie; odtwórz z opisu). Skrypt woła `qas.call_retry("get_test_case", {..., "tcase": str(seq), "richTextFormat": "html"})` przez importlib. Po stronie serwera tagi blokowe (`li/p/br/pre/ol/ul`) zamienia na spację, pozostałe zdejmuje i robi `html.unescape`. Po stronie pliku zdejmuje płoty ```, backticki, `*`, znaczniki list i linki `[t](u)`→t. Potem porównuje **ciąg znaków bez białych znaków** (porównanie słowami dawało fałszywe różnice przy odklejonej interpunkcji). Tytuł, priorytet, tagi, folder, `requirements` (posortowane) i `customFields` porównuje dokładnie. Wynik: 9/9 OK, bez ani jednej fałszywej różnicy. Kontrola dodatnia (celowo zmieniony znak) wykryta.

2026-11-02 (Bug #2827, seq 2065–2069 + update 35/153): 7 fałszywych różnic — autolink w 6 i nowy wariant w E: **tylda `~` → `\~`** w eksporcie Markdown (`FullyQualifiedName~…` w poleceniu `dotnet test` w zwykłym tekście); odczyt HTML pokazał dosłowne `~`. `verify_norm2.py` odtworzony (autolink, `\_`, zero wiodące, puste linie przy ```) → 7/8, ósmy rozstrzygnięty odczytem HTML. Gdy normalizujesz, zdejmuj ogólnie `\` przed znakami interpunkcji Markdown (`\_`, `\~`, `\*`…), nie pojedyncze przypadki. Import `qas.py` przez importlib zostawia `scripts/__pycache__/` w `Claude_Skills` (nieignorowany) — usuń przed commitem.

**Wycinek briefu dla korekt pliku podglądu:** mechaniczną podmianę tekstu w pliku podglądu zlecaj jako zamianę bajt-w-bajt w surowym tekście (z licznikiem przed zapisem), nigdy jako wczytanie i ponowny zapis JSON — `json.dump(..., indent=…)` przeformatował plik z 818 do 1749 linii, a porównanie z kopią przed korektą traci sens (K2 Bug #2442, worker słusznie się zatrzymał).

**Why:** porównanie w verify nie normalizuje eksportu Markdown serwera, a treść wysłana `push`/`update` jest poprawna.

**How to apply:** przy „RÓŻNICA … live: (puste)” po bloku kodu jeden `mcp__qasphere__get_test_case` rozstrzyga, zanim zlecisz korektę. To błąd do poprawienia w `Claude_Skills/QA Sphere — Test Generator/scripts/qas.py`. Druga pułapka z tego samego zestawu: worker potrafi zapisać w bloku kodu podwójne ukośniki (`sed 's/\\(…\\)/\\1/'`), a w kodzie Markdown nic się nie odescapowuje. Recenzent i lint tego nie łapią, więc przy bramie przejrzyj polecenia z ukośnikami.

2026-11-10 (PBI #2933, update 720 i 721): nowy wariant. Wcięty akapit pod punktem listy w `precondition` (`3. …\n\n   Limit…`) daje `RÓŻNICA … plik: (puste) / live: Limit…`. Serwer trzyma akapit w `<li>` punktu 3 (`<li><p>…</p><p>Limit…</p></li>`), a `verify` rozjeżdża tylko podział linii. Odczyt `get_test_case` 720 w HTML potwierdził pełną treść, więc to fałszywa różnica.

- 2026-11-12 (PBI #1548, seq 2441–2476): serwer zwraca `[TEST ONLY]` jako `\[TEST ONLY]` (7 fałszywych różnic) i `requirements` w innej kolejności (3); treść poprawna — sprawdzenie skryptem z `norm_text` + porównanie zbiorów.

- 2026-11-12 (Bug #2951, seq 2480–2486): prostsza droga niż skrypt normalizujący — pusta linia **po zamykającym ```** w pliku podglądu (korekta u autora, Spark `high`, ~3,5 min) dała pełne `verify` 0 różnic bez ponownej wysyłki: serwer i tak trzyma akapit osobno, więc plik po prostu zrównał się z eksportem. Zlecaj ją od razu w briefie generatora: „po każdym zamykającym ``` pusta linia”.

Powiązane: [[qasphere-indeks]], [[qasphere-mcp-server]].
