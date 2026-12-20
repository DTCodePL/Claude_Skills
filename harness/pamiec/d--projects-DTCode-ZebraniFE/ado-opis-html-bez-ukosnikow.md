---
name: ado-opis-html-bez-ukosnikow
description: "W opisie HTML work itema ADO (MCP azure-devops) łam linie w <pre> przez <br>, nie \\n; unikaj odwrotnych ukośników — zapisały się dosłownie"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 23e454b7-ade8-4fc9-8725-3bbbdf7e1b26
  modified: 2026-09-27T22:24:10.481Z
---

2026-09-28, task FE 2461 (PBI 2460): opis wysłany przez `wit_work_item_write` `add_child` z blokami
`<pre><code>` łamanymi sekwencją `\n` zapisał się z **dosłownym** `\n` w treści, a `D:\projects\…`
i `\b` w poleceniu grep — z podwójnym ukośnikiem. Pola proste (`iterationPath` `Zebrani.pl\\Sprint 1`)
przeszły poprawnie, więc problem dotyczy długich treści HTML; przyczyny (narzędzie czy moje
escapowanie) nie ustaliłem.

**Why:** blok kodu w jednej linii z literałami `\n` i zepsute ścieżki są nieczytelne dla wykonawcy,
a zadanie w ADO ma być samowystarczalne ([[ado-zadanie-musi-byc-samowystarczalne]]).

**How to apply:** w opisach ADO łam linie w `<pre>` przez `<br>`, ścieżki Windows pisz ukośnikami
(`D:/projects/...`), w poleceniach unikaj `\b` i innych sekwencji z odwrotnym ukośnikiem. Po zapisie
przejrzyj `System.Description` w odpowiedzi narzędzia — szukaj `\\n` i `\\\\`.
