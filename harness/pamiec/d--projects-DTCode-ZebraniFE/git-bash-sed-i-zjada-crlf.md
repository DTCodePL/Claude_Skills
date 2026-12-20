---
name: git-bash-sed-i-zjada-crlf
description: sed -i w Git Bash na Windows zamienia CRLF na LF w CAŁYM pliku — podmiana jednego słowa w pliku .cs zmienia 250+ linii; przed eksperymentem kopia i cmp po przywróceniu
metadata:
  node_type: memory
  type: feedback
  originSessionId: 0f8d0494-5eeb-4291-b1eb-e68ea334a75c
  modified: 2026-09-23T17:37:25.871Z
---

2026-09-23 (PBI #2273, ZebraniBE): na czas pomiaru podmieniłem w rendererze `.Lazy(` na
`.LazyWithCache(` przez `sed -i`, potem odwróciłem tą samą komendą. Treść wróciła, ale plik
stracił wszystkie 258 znaków CR (repo ma `end_of_line = crlf`, `core.autocrlf=true`); git
ostrzegł „LF will be replaced by CRLF”. Uratowała kopia sprzed eksperymentu (`cp` + `cmp`).

**Why:** GNU sed z Git Bash przy `-i` zapisuje plik z końcami LF — różnica niewidoczna w treści,
a w diffie wygląda jak przepisanie całego pliku (i miesza się z pracą wykonawcy).

**How to apply:** tymczasowe podmiany w plikach CRLF rób narzędziem `Edit` albo PowerShellem,
nie `sed -i`. Przed każdym eksperymentem na cudzym pliku: kopia do scratchpadu (uwaga: `/tmp`
w Git Bash to inny katalog niż scratchpad sesji), po przywróceniu `cmp` z kopią — dowodem
jest identyczność bajtów, nie „treść się zgadza”. Powiązane: [[bash-heredoc-zjada-odwrotne-ukosniki]].

**Pomiar końców linii też nie przez grep** (2026-09-23, ten sam PBI): `grep -c $'\r$'` w Git Bash
zwrócił 126/126 („wszystko CRLF”) na pliku, który miał same LF — git w tym czasie ostrzegał
„LF will be replaced by CRLF”. Wiarygodnie: `git ls-files --eol -- <plik>` (kolumna `w/`) albo
liczenie bajtów w Pythonie (`b.count(b'\r\n')` wobec `b.count(b'\n')`). Pliki pisane narzędziem
`Write` przez agentów (wykonawca, tester) mają LF — przy `core.autocrlf=true` git normalizuje je
przy commicie, więc to nie defekt do korekty, tylko szum w ostrzeżeniach.
