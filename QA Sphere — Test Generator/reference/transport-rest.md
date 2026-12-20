# Transport zapasowy — REST

Używaj **tylko** wtedy, gdy Krok 0 nie znalazł narzędzi MCP `qasphere`, a `curl` jest dostępny (claude.ai / `bash_tool`). Intencje i reguły są te same co wyżej — zmienia się mechanika wywołań i format treści (**HTML**).

```
BASE_URL  = https://dtcode.eu1.qasphere.com/api/public/v0
API_KEY   = wartość zmiennej środowiskowej QASPHERE_API_KEY — klucza NIE wpisuje się do tego pliku ani repozytorium (repo jest publiczne)
AUTH      nagłówek: Authorization: ApiKey <API_KEY>
```

**Body zawsze z pliku UTF-8** (`--data-binary @plik.json`), **nigdy** jako literał w poleceniu — literał przechodzi przez kodowanie powłoki Windows i to najbardziej prawdopodobna przyczyna „zniszczonych" diakrytyków z 2026-09-06. Odczyty weryfikuj po bajtach, nie po wyglądzie w konsoli (Git Bash renderuje UTF-8 jako `���`, choć dane są poprawne).

**HTML w treści**: akapity `<p>…</p>`, listy `<ol><li>…</li></ol>`, dane wieloliniowe `<pre>…</pre>`, wyróżnienia `<b>`/`<i>`. REST **zapisuje Markdown dosłownie** — gwiazdki i `\n` trafią do podglądu jako tekst.

```bash
# lista projektów → { projects: [{ id, code, title, links?: [{url,text}], archivedAt? }] }
curl -s -H "Authorization: ApiKey $API_KEY" "$BASE_URL/project"

# foldery (na REST limit 200 działa)
curl -s -H "Authorization: ApiKey $API_KEY" "$BASE_URL/project/$PROJECT/tcase/folders?limit=200"

# upsert folderów — ścieżka ZAWSZE od ROOT; ostatni ID = liść
cat > folders.json <<'JSON'
{"folders":[{"path":["Zebrani.pl","Klienci właściciela","Lista i filtry (PBI 1574)"],"comment":"<p>Testy listy klientów właściciela. PBI #1574.</p>"}]}
JSON
curl -s -X POST -H "Authorization: ApiKey $API_KEY" -H "Content-Type: application/json; charset=utf-8" \
  --data-binary @folders.json "$BASE_URL/project/$PROJECT/tcase/folder/bulk"
# → {"ids":[[30,73,74]]}  → folderId = 74

# utwórz test case (HTML) → 201 {"id":"...","seq": N}
cat > tc.json <<'JSON'
{
  "type":"standalone",
  "folderId":74,
  "title":"Właściciel powinien zobaczyć błąd, gdy poda NIP o niepoprawnej długości",
  "priority":"high",
  "precondition":{"text":"<p>Środowisko: https://pre.zebrani.pl. Zalogowany jako właściciel (wlasciciel.demo@zebrani.pl / Zebrani-Wlasciciel2!). Otwarte <i>Ustawienia → Dane firmy</i>.</p>"},
  "steps":[
    {"description":"<p>W polu NIP wpisz <b>123-456-78</b> (9 znaków zamiast 10).</p>","expected":"<p>Pole NIP zostaje oznaczone jako błędne.</p>"},
    {"description":"<p>Kliknij <b>Zapisz</b>.</p>","expected":"<p>Formularz nie zostaje wysłany, pod polem NIP pojawia się komunikat: <i>Nieprawidłowy NIP</i>.</p>"}
  ],
  "tags":["walidacja","dane-firmy"],
  "requirements":[{"text":"PBI #1574 — Klienci właściciela: lista z filtrami","url":"https://dev.azure.com/DTCode/Zebrani.pl/_workitems/edit/1574"}],
  "customFields":{"automation":{"value":"Planned"}}
}
JSON
curl -s -X POST -H "Authorization: ApiKey $API_KEY" -H "Content-Type: application/json; charset=utf-8" \
  --data-binary @tc.json "$BASE_URL/project/$PROJECT/tcase"

# duplikaty
curl -s -H "Authorization: ApiKey $API_KEY" "$BASE_URL/project/$PROJECT/tcase?search=NIP"

# custom fieldy — endpoint ISTNIEJE (zmierzone 2026-09-22), użyj go zamiast reguły "spróbuj i ponów"
curl -s -H "Authorization: ApiKey $API_KEY" "$BASE_URL/project/$PROJECT/custom-field"

# załącznik (np. skrypt SQL) — multipart, pole `file`; 50 MiB. Batch: POST /file/batch (pole `files`, do 100)
curl -s -H "Authorization: ApiKey $API_KEY" -F 'file=@"dane-testowe.sql"' "$BASE_URL/file"
# → 201 {"id":"…","stableUrl":"/api/file/…","url":"https://…/api/file/…"}
# Referencję wstaw w steps[].data[].file (jak w 4d) albo w pole `files` test case'a — pole dostępne
# TYLKO na REST. Pobranie pliku wymaga uwierzytelnienia (bez klucza → 401).

# napraw pomyłkę (bez pola type; steps/tags = pełna podmiana)
curl -s -X PATCH -H "Authorization: ApiKey $API_KEY" -H "Content-Type: application/json; charset=utf-8" \
  --data-binary @patch.json "$BASE_URL/project/$PROJECT/tcase/$SEQ"
```

**Custom fieldy na REST**: użyj `GET /project/{P}/custom-field` (zmierzone 2026-09-22 — endpoint istnieje, dawna reguła „spróbuj, po 400 ponów bez" była obejściem jego nieznajomości). Dopiero gdyby odczyt zawiódł, wróć do obejścia: wyślij `"customFields":{"automation":{"value":"Planned"}}`, a przy 400 **ponów bez `customFields`** i zaznacz to w raporcie.

Zasady pushu jak w Kroku 6: seryjnie z ~0,1 s przerwy; zapisuj `seq`/`id` w pliku payloadów; przy 4xx/5xx pokaż błąd i napraw payload; przy 429 odczekaj 1 s i ponów; `DELETE` nie istnieje (404) — pomyłkę naprawia `PATCH` po `seq`.
