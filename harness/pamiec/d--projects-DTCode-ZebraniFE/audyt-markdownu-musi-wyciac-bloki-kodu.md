---
name: audyt-markdownu-musi-wyciac-bloki-kodu
description: "Regex po backtickach w markdownie paruje się przez bloki ``` i przestaje łapać cokolwiek - objaw to audyt kończący się zerem sprawdzonych pozycji, czyli zielone nic"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2b40da25-1fad-4bf0-8b7f-899c3e9d861a
  modified: 2026-09-03T17:59:53.892Z
---

Skrypt wyciągający z markdownu spany w pojedynczych backtickach (`` `...` ``) **musi najpierw
wyciąć bloki ogrodzone trzema backtickami**. Inaczej backticki ogrodzenia parują się z inline'owymi,
całe parowanie przesuwa się o jeden i regex przestaje łapać cokolwiek.

Objaw jest podstępny, bo wygląda jak sukces: audyt kończy się komunikatem
**„sprawdzonych: 0, martwych: 0"** i kodem wyjścia 0. Bramka przechodzi, nie sprawdziwszy niczego.

Konkretnie (2026-09-03, kontrola ścieżek w `CLAUDE.md`): na 769 spanów regex znalazł **jeden**
token zaczynający się od korzenia backendu — i był nim cały wielolinijkowy blok kodu wraz
z rysunkiem strzałek. Po wycięciu ogrodzeń: 26 realnych ścieżek.

Poprawka to dwie rzeczy naraz:
- `FENCED = re.compile(r"^```.*?^```", re.M | re.S)` i `text = FENCED.sub("", text)` **przed** szukaniem;
- zakaz nowej linii w samym spanie: `` re.compile(r"`([^`\n]+)`") `` — inline'owy span nigdy
  nie przechodzi przez linię, a to drugie zabezpieczenie łapie resztki niesparowanych ogrodzeń.

**Why:** to jest ten sam błąd co [[figma-green-audit-false-positives]] i
[[zebrani-bramka-mierzy-nieotwarty-komponent]], tylko w drugą stronę: nie fałszywy alarm, lecz
**fałszywe zero**. Fałszywy alarm boli i zmusza do reakcji; fałszywe zero jest ciche i zamyka temat.

**How to apply:** każdy audyt musi wypisywać **ile pozycji sprawdził**, nie tylko ile znalazł
błędów — zero sprawdzonych to awaria narzędzia, nie czysty wynik. I udowodnij, że bramka łapie:
puść ją na wersji sprzed zmiany (`git show HEAD:plik`), gdzie znane błędy jeszcze są. Tu stara
wersja `CLAUDE.md` dała 10 martwych ścieżek przy 0 w nowej — dopiero to czyni wynik dowodem.
Powiązane: [[skrypt-przed-audytem-agentowym]], [[zebrani-audyt-dokumentacji-falszywe-alarmy]].
