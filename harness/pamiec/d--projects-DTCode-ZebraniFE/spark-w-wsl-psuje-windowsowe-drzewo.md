---
name: spark-w-wsl-psuje-windowsowe-drzewo
description: Spark pracuje w WSL na tym samym drzewie Windows i potrafi je uszkodzić — podmienił binarkę esbuild na linuksową i rozwalił git config
metadata: 
  node_type: memory
  type: project
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-12-20T17:44:29.815Z
---

**Zakres: host WSL (`-MuseHost wsl`, od 2026-11-01 tryb awaryjny).** Na hoście `windows` Spark pracuje na natywnych Node i dotnet, bez interopu (skill `external-workers`); poniższe pułapki dotyczą wyłącznie przebiegów przez WSL.

Spark (`muse`) na hoście WSL dostaje `--workspace /mnt/d/projects/...`, czyli **to samo drzewo robocze,
w którym pracuję na Windowsie**. To nie jest kopia. Dwa razy w jednym dniu uszkodził je tak,
że narzędzia Windows przestały działać:

**1. `node_modules/@esbuild` — podmieniona platforma.** Po przebiegu Sparka w `ZebraniFE`
katalog zawierał **wyłącznie `linux-x64`**; `win32-x64` zniknął. Objaw: `npm test` i
`npm run build` padają z `generateBinPath` w `esbuild/lib/main.js`, bez ani jednego błędu
w kodzie. `package-lock.json` był nietknięty — to `npm install` wykonany w WSL zamienił
pakiet platformowy. Naprawa: `npm ci` po stronie Windows.

**2. `git config core.autocrlf` = `core.eol`.** Dosłowny napis jako wartość (przestawione
argumenty `git config`). Każde polecenie gita w repo kończyło się wtedy
`fatal: bad boolean config value`. Naprawa: `git config core.autocrlf true` (tak było
wcześniej — świadczą o tym ostrzeżenia „LF will be replaced by CRLF").

**Why:** to zmienia odpowiedź na pytanie „czy puszczać więcej agentów naraz". Spark nie jest
tylko wolny — **jest niebezpieczny dla współdzielonego drzewa**. Równoległość wymaga izolacji
(`isolation: "worktree"` z własnym `node_modules`), a nie samego rozdzielenia plików. NIEAKTUALNE jako wymóg: bieżąca praktyka to współdzielone drzewo z rozłącznymi plikami i zakazem `npm install` (AGENTS.md); izolacja worktree nie jest stosowana.

**How to apply:** po KAŻDYM przebiegu Sparka na repozytorium frontendowym sprawdź
`ls node_modules/@esbuild/` i `git config --get core.autocrlf`, **zanim** zdiagnozujesz
cokolwiek innego — oba objawy udają defekt kodu. Nie ufaj też jego opisowi stanu drzewa:
w dwóch raportach z rzędu twierdził, że widzi „pełny dyf CRLF/LF" i że popsuty `git config`
jest „sprzed mojej pracy" — realny diff wynosił 23 i 33 pliki, a git działał tuż przed jego
przebiegiem.

Pokrewne: [[spark-nie-zbuduje-dotnet-w-wsl]],
[[ng-test-pada-przez-pozostawiony-dev-server]]

## Uzupełnienie 2026-09-14: w WSL nie było wtedy (2026-09-14) ŻADNEGO Node'a — Spark na FE pisał na ślepo

**NIEAKTUALNE od 2026-09-24:** `-Access write` daje Sparkowi Node z Windows (pętla lint/test) — skill `external-workers`. Opis poniżej to stan z 2026-09-14.

Przebieg Sparka na `ZebraniFE` (PBI #2020) nie mógł uruchomić nawet `npm run lint`: `node: not found`,
shim npm odpowiada `WSL 1 is not supported. Please upgrade to WSL 2`, a wywołanie windowsowego
`/mnt/c/Program Files/nodejs/node.exe` z tej powłoki pada na `UtilBindVsockAnyPort` (uszkodzony interop).
Skutek: zero weryfikacji po stronie workera — ani lint, ani `tsc`, ani testy. Kod był w 95% poprawny,
ale trzy usterki (reguła `no-base-to-string`, test z błędnym indeksem, asercja o `disabled` na
`ngMenuTrigger`, który ma `softDisabled = true` i ustawia tylko `aria-disabled`) wyszły dopiero na Windows.

**How to apply:** brief FE dla Sparka pisz od razu jako „napisz kod, weryfikację zrobi zleceniodawca";
w kolejce po przebiegu ZAWSZE: `npm run lint:fix` → `npm run format` → `npm test` → `npm run build`
na Windows, z rezerwą czasu na 2–3 drobne poprawki. Dobra strona: bez Node'a Spark nie ma czym zepsuć
`node_modules` (esbuild win32 przetrwał nietknięty).
