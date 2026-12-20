---
name: qasphere-pliki-i-cli
description: "Załącznik w QA Sphere (np. SQL dla testera) = upload REST POST /file + referencja przez MCP w steps[].data[].file; 27 narzędzi MCP to podzbiór API; Hypersequent ma własny skill do qas-cli — nie instalujemy"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 5088d255-283b-452e-b29f-1bc145585930
  modified: 2026-09-22T11:40:54.629Z
---

## Załącznik do test case'a — combo REST + MCP (zmierzone 2026-09-22 na `ZEB/612`)

**MCP nie wgrywa plików** (schemat wprost: „Files cannot be uploaded through MCP"). Bajty idą przez
REST, referencja przez MCP:

1. `POST /api/public/v0/file`, `multipart/form-data`, pole **`file`** (batch: `/file/batch`, pole
   `files`, do 100 plików / 500 MiB). Limit 50 MiB. → `201 {id, stableUrl, url}`.
2. W `create_test_case`/`update_test_case`: `steps[].data[] = {type:"file", label, file:{id,
   fileName, mimeType, size, stableUrl, url}}`.

Pułapki:

- Upload zwraca **tylko** `id`/`stableUrl`/`url`, a MCP **wymaga** `fileName`, `mimeType`, `size` —
  dokładasz je sam, serwer **zapisuje bez weryfikacji** (nie ma ich z czym porównać). `size` licz
  z pliku, nie zgaduj.
- Zadeklarowany `mimeType` **nie steruje serwowaniem**: `.sql` podany jako `application/sql` wraca
  z `Content-Type: text/plain; charset=utf-8`. To metadana do wyświetlenia.
- **Pobranie wymaga uwierzytelnienia** — bez klucza/sesji adres pliku daje **401**. Tester musi być
  zalogowany w QA Sphere; linku nie wklei się na zewnątrz. Treść wraca bajt w bajt.
- **Pole `files` na poziomie test case'a** istnieje w API (docs: „referenced in the `files` field of
  public test case create/update"), ale **MCP go nie wystawia** — przez MCP jedyną drogą są dane kroku.
- Plik po wgraniu **zostaje** — MCP nie ma narzędzia kasującego. Wgrywaj po akceptacji podglądu.
- Dla **krótkiego** skryptu lepsze jest `data: [{type:"text", format:"sql", text:"…"}]` — tester
  kopiuje z kroku, nic nie pobiera. Plik dopiero, gdy skrypt jest realnie długi.

## 27 narzędzi MCP to PODZBIÓR publicznego API

Ustalone z drzewa poleceń `qas-cli`. Poza MCP zostają: **upload plików**, `audit-logs list`,
`projects create`, `test-plans create`, `runs clone`, `runs logs create`, `settings update-statuses`,
`users list`. Marketing QA Sphere („the full set of tools allowed by your role — 27 in total") nie
znaczy „całe API". Potrzeba czegoś z tej listy → REST albo CLI.
Endpoint custom fieldów na REST **istnieje**: `GET /project/{KOD}/custom-field` (reguła „spróbuj,
po 400 ponów bez" ze skilla v1.2 była obejściem jego nieznajomości).

## Dokumentacja QA Sphere jako Markdown

Do adresu strony docs dopisz **`.md`** — `https://qasphere.com/docs/api/upload_file.md`,
`…/docs/cli/agent-skill.md`. Czysty tekst zamiast HTML-a Next.js; przy `>= 400` wróć do zwykłego
adresu. Działa na całym `qasphere.com/docs`.

## Skill agentowy Hypersequent (`qas-cli`) — świadomie NIE instalujemy

`npx skills add Hypersequent/qas-cli` wstawia vendorowy SKILL.md (v0.5.0, 12,5 kB) do **CLI**
`qas-cli` — trzeci transport nad tym samym API, obok MCP i REST. Decyzja 2026-09-22: **nie**, bo
(a) nie daje możliwości, których nie mamy, (b) jego opis („accessing the full QA Sphere public API")
kolidowałby z wyzwalaczem [[qasphere-testy-zebrani]] / skilla `qasphere-test-generator`, który musi
wygrywać — tylko on niesie regułę ROOT, brak delete i doktrynę pokrycia, (c) trzecia ścieżka
poświadczeń, w tym plik **`.qaspherecli` szukany od cwd w górę** (może wylądować w repo).

**Gdzie CLI ma sens: CI, nie generowanie.** `qasphere junit-upload` / `playwright-json-upload` /
`allure-upload` wrzuca wyniki automatów do runu jednym poleceniem (tworzy run, `--create-tcases`,
załączniki), sam obsługuje 429 (Retry-After + backoff, 5 prób ~30 s). Gdy dojdą taski „E2e tests" —
to jest gotowa odpowiedź, w pipelinie. Wymaga Node 22+ i `QAS_TOKEN`+`QAS_URL`.

**Wiązanie wyników z test case'ami idzie przez marker w nazwie testu**: `ZEB-123` gdziekolwiek
w nazwie, albo adnotacja Playwrighta `{type:"test case", description:"<url>"}`, albo link TMS
w Allure. Jeśli kiedyś podepniemy E2E, tę konwencję trzeba ustalić **przy tworzeniu** test case'ów.

Powiązane: [[qasphere-mcp-server]], [[qasphere-api-bez-delete]], [[qasphere-testy-zebrani]].
