# Krok 4a–4b — Odczyty przygotowawcze i foldery

## 4a. Odczyty przygotowawcze (read-only, przed budową payloadów)

1. **Custom fieldy** — `list_custom_fields(projectCode)`. Klucz w `customFields` = `systemName`; wartość dropdownu = **string z `options[].value`**, nigdy `id`. Pole `automation` (dropdown: `Planned`, `Cannot be Automated`, `In Progress`, `Automated`, `Broken`) dołącz jako `"customFields": {"automation": {"value": "Planned"}}` **tylko gdy istnieje i ma `enabled: true`** (świeżo wygenerowane testy są manualne → `Planned`, chyba że user powie inaczej); gdy go nie ma — payload bez `customFields`, zaznacz to w raporcie. Pola `required` z `defaultValue` (w ZEB: `module`, `page`, domyślnie `-`) **pomijaj** — serwer wstawia wartość domyślną.
2. **Foldery** — `list_folders(projectCode, limit: 100, offset, sortField: "id", sortOrder: "asc")`. **Max 100 na stronę**: powtarzaj z `offset += 100`, aż `offset + data.length >= total`. `parentId: 0` = najwyższy poziom drzewa.
3. **Duplikaty** — `list_test_cases(projectCode, search: "<nazwa feature'a lub charakterystyczny fragment tytułu>", limit: 100)` oraz, po ustaleniu folderu-liścia, `list_test_cases(projectCode, folders: [leafId], limit: 100)`; porównaj tytuły z planem. `count_test_cases` z tymi samymi filtrami, gdy wystarczy liczba. Wykrywanie duplikatów przez AI w UI QA Sphere działa **tylko do 500 test case'ów w projekcie** — w większych (ZEB: > 600) ta kontrola jest **jedyna**.

## 4b. Foldery (wymagany `folderId`)

> ⚠️ **Nowe foldery ZAWSZE zagnieżdżaj w folderze-korzeniu projektu.** Każda tworzona ścieżka
> (`path`) MUSI zaczynać się od tytułu **folderu-korzenia projektu** — pozycji najwyższego poziomu
> reprezentującej cały projekt (zwykle nazwanej jak projekt/produkt, np. `Zebrani.pl`, `Ustawożerca`).
> **Nigdy** nie twórz folderu na najwyższym poziomie **obok** korzenia projektu — to rozbija strukturę
> drzewa, a QA Sphere **nie ma delete** ani w MCP, ani w REST, więc takiego błędu nie da się cofnąć.

1. **Ustal folder-korzeń projektu `ROOT`**: z listy folderów weź pozycję z `parentId: 0` o tytule odpowiadającym projektowi (porównaj z `title` z Kroku 1). Zapamiętaj jego **dokładny tytuł** — ze znakami diakrytycznymi tak, jak jest zapisany — aby dopasować istniejący folder zamiast tworzyć duplikat. Gdy korzenia jeszcze nie ma → będzie to pierwszy segment ścieżki (utworzy się automatycznie). Gdy jest kilku kandydatów z `parentId: 0` i wybór jest niejednoznaczny → **zapytaj usera**.
2. Rekomendacja ścieżki: `[ROOT, "<Moduł>", "<Feature>"]` (minimum `[ROOT, "<Moduł/Feature>"]`). Kategorię (happy/negatywny/walidacja) oznaczaj **tagiem**. Jeśli projekt ma własną konwencję podfolderów (np. `"<Feature> (PBI 1234)"`) — trzymaj się jej, ale **zawsze pod `ROOT`**.
3. Utwórz/uzupełnij ścieżkę idempotentnie:
   ```
   upsert_folders(projectCode, folders: [
     { path: ["Zebrani.pl", "Klienci właściciela", "Lista i filtry (PBI 1574)"],
       comment: "Testy listy klientów właściciela — filtry, stany puste, paginacja. PBI #1574." }
   ])
   → { ids: [[30, 73, 74]] }   // folderId = 74 — OSTATNI element = liść; pierwszy to ROOT
   ```
   Istniejące segmenty są reużywane po dokładnym tytule. `comment` pomiń (lub `null`) dla folderów już istniejących, żeby nie nadpisać ich opisu.
   > Pominięcie `ROOT` na początku `path` (np. `path: ["Klienci właściciela"]`) utworzy folder na najwyższym poziomie, **obok** projektu — **to błąd**. Zawsze prefiksuj ścieżkę tytułem `ROOT`.
   W podziale pracy (plik `reference/podzial-pracy.md`): generator zapisuje docelową ścieżkę folderu w pliku podglądu
   (Krok 5), a folder tworzy architekt przez `qas.py folders` po akceptacji podglądu — generator nie woła
   `upsert_folders` (ani przez MCP, ani przez REST).
