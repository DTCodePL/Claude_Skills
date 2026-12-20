---
name: playwright-mcp-pobranie-pliku-zrywa-karte
description: "Prawdziwe pobranie pliku (blob + anchor.click) w Playwright MCP zrywa kartę — pobrań nie dowodzi się w przeglądarce, tylko testem jednostkowym"
metadata:
  node_type: memory
  type: reference
  originSessionId: ffcd7735-a986-4f9c-a211-a0497d78876b
  modified: 2026-09-26T10:13:59.505Z
---

Zmierzone 2026-09-26 (PBI #2334, pobieranie PDF kodów QR): każde prawdziwe pobranie pliku w
aplikacji (`URL.createObjectURL` + `<a download>.click()`) pod Playwright MCP **zrywa kartę**
(znika z `browser_tabs`, „Connection closed”, sesja bywa wylogowana) — 6 niezależnych
odtworzeń, także z CDP `Browser.setDownloadBehavior` uzbrojonym przed klikiem i bez żadnej trasy.
Pierwszy przebieg tego samego dnia raz przeszedł z CDP — obejście jest niestabilne, nie reguła.
Dodatkowo `browser_run_code_unsafe` nie ma `setTimeout`/`process` — opóźnienie tylko przez
`page.waitForTimeout()`.

**Jak stosować:** w briefie Playwright nie żądaj dowodu „N pobrań z nazwami i czasami”. Stan UI
w trakcie przygotowania (toast, zamknięte okno) łap trasą, która **nigdy nie kończy** żądania
(`await new Promise(() => {})`) — wtedy `anchor.click()` nie pada; liczbę i kolejność pobrań
dowodzi test jednostkowy (`HttpTestingController`). Trasę dławiącą stosuj wyłącznie na
konkretny endpoint, nie na całą sieć (spowalnia nawigację i resolvery).

Powiązane: [[zrzut-wykonawcy-trzeba-obejrzec]], [[workerzy-indeks]].
