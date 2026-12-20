---
name: qasphere-api-niszczy-diakrytyki
description: "OBALONE 2026-09-22: QA Sphere trzyma polskie znaki przez REST i MCP — mojibake z 2026-09-06 to był klient (literał w powłoce Windows / konsola), nie serwer; reguła ASCII-only nie obowiązuje"
metadata:
  node_type: memory
  type: reference
  originSessionId: 29fb6f24-6924-465c-a673-d2cc6759b237
  modified: 2026-09-22T08:27:26.406Z
---

**Stan na 2026-09-22 — ustalenie z 2026-09-06 jest nieaktualne.** Pomiar odwracalny na `ZEB/612`:
tytuł `Proba: żółć ąćęłńóśźż — „test"` wysłany przez MCP `update_test_case` **i** przez REST
`PATCH` (`curl --data-binary @plik.json`, plik UTF-8 z `json.dumps(ensure_ascii=False)`) wraca
**bajt w bajt** — w `GET` z REST (sprawdzone na bajtach: `\xc5\xbc\xc3\xb3…`) i w `get_test_case`
z MCP. To samo dla precondition i kroków (`Środowisko`, `Hasło`, `zł`, `„"`).

Co poszło nie tak 2026-09-06 — dwa kandydaty, nie do rozstrzygnięcia wstecz:

1. **Klient**: body jako literał w poleceniu powłoki Windows (cp1250) albo odczyt wyniku w konsoli
   Git Bash, która renderuje poprawny UTF-8 jako `���` — 2026-09-22 `repr()` w Pythonie pokazał dokładnie
   taki „mojibake" przy poprawnych bajtach. Najbardziej prawdopodobne.
2. **Serwer** naprawiony w 26W36 „Osnova" (2026-09-22 to pierwszy pomiar po wydaniu).

**Jak stosować:** treść po polsku **z ogonkami**, `—`, `„"`, `…`. Nie dopisuj już do precondition
zdania o „ograniczeniu QA Sphere". Zestawy ZEB `seq 489–612` są ASCII-only z powodu tamtego
ustalenia i **zostają, jak są** — nie przepisuj ich. Na REST body **zawsze z pliku UTF-8**
(`--data-binary @plik`), nigdy jako literał; wynik weryfikuj po bajtach, nie po wyglądzie w konsoli.

Lekcja ogólna: **mojibake w konsoli to nie dowód na zepsute dane** — sprawdź `.encode("utf-8")`
albo odczytaj drugą, niezależną ścieżką, zanim zapiszesz „serwer niszczy znaki" jako regułę.

Powiązane: [[qasphere-mcp-server]], [[qasphere-api-bez-delete]], [[qasphere-testy-zebrani]].
