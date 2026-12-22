# Szablon briefu generatora

~~~markdown
## Kontekst
JESTEŚ WYKONAWCĄ. Piszesz manualne przypadki testowe QA Sphere do pliku JSON. NIE wysyłasz niczego do QA Sphere —
nie wołaj `create_test_case`, `update_test_case` ani `upsert_folders`.
Specyfikacja formatu i treści: <ścieżka SKILL.md> i wskazane w nim pliki `reference/` — przeczytaj w całości Kroki 2–5.
Kontekst projektu (custom fieldy, drzewo folderów, istniejące przypadki): <katalog>/context.json.
Muse Spark (bez MCP) nie dociąga danych z QA Sphere sam — brakujące foldery i istniejące przypadki są w tym
briefie (foldery w Decyzjach, przypadki w zakresie przeglądu).
Repozytoria i dokumentacja tylko do odczytu: <ścieżki>. Bez gita zmieniającego stan, bez npm i dotnet.

## Zadanie
Work item: <PBI/Bug #nr — tytuł dosłownie z ADO> (<link>). Zmiana: <commity albo zakres `git log` / `git diff`>.
Dokumenty produktowe (`zatwierdzony`): <ścieżki>. Makiety — wyłącznie jako `links`: <linki do node'ów>.
Zakres przeglądu (Krok 2b): foldery <id — ścieżka>, przypadki w `existing[]` w context.json z pełną treścią — każdy
dostaje werdykt w `review[]`. Zmiany zachowania, które mogą unieważnić istniejące przypadki: <lista>.

## Decyzje
- Folder(y): <ścieżka od korzenia projektu albo `folders[]` z kluczami>; komentarz folderu: <tekst>.
- `requirements`: <wpis>. Tag funkcji: <tag>. `customFields`: <np. automation = Planned>.
- Środowisko i konta: <URL, konta, hasła, sprzedawca i PIN>.
- Znane defekty: <Bug #…>. Przypadek opisuje zachowanie **poprawne** — nie obchodź defektu w krokach.
- Świadomie poza zakresem: <lista>.

## Wynik
<katalog>/qasphere-payloads-<PROJECT>-<slug>.json w kształcie z Kroku 5, z `key` przy każdym przypadku.
W pliku ustaw `transport: "mcp"` i treść w Markdown — publikuje architekt przez `qas.py`; docelową ścieżkę
folderu zapisz w pliku, folderu nie twórz.
Przed oddaniem: `python3 <ścieżka qas.py> lint <plik> --context <katalog>/context.json` — zero błędów.
Raport: przegląd (zostają / aktualizacja / `[Removed]` — liczby), liczba nowych przypadków wg priorytetu i kategorii, pominięte kategorie z powodem, fakty niepotwierdzone w kodzie
(i co przyjęto). Bez wklejania treści przypadków.

Jeśli błędne założenie, sprzeczność albo luka zmienia wynik (zachowanie, dane,
bezpieczeństwo, kontrakt, tekst dla użytkownika albo listę plików), ZATRZYMAJ SIĘ
i zgłoś to. Drobną nieścisłość, dla której repozytorium pokazuje jedną poprawną
wartość (numer linii, literówka, przeniesiony plik), popraw, pracuj dalej i opisz
w raporcie.

## Wymagana sekcja raportu
Co uważasz za błędne w tym briefie?
~~~
