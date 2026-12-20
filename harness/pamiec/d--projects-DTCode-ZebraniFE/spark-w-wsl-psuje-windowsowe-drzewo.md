---
name: spark-w-wsl-psuje-windowsowe-drzewo
description: Spark pracuje w WSL na tym samym drzewie Windows i potrafi je uszkodzić — podmienił binarkę esbuild na linuksową i rozwalił git config
metadata: 
  node_type: memory
  type: project
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-09-07T17:52:51.943Z
---

Spark (`muse`) dostaje `--workspace /mnt/d/projects/...`, czyli **to samo drzewo robocze,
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
(`isolation: "worktree"` z własnym `node_modules`), a nie samego rozdzielenia plików.

**How to apply:** po KAŻDYM przebiegu Sparka na repozytorium frontendowym sprawdź
`ls node_modules/@esbuild/` i `git config --get core.autocrlf`, **zanim** zdiagnozujesz
cokolwiek innego — oba objawy udają defekt kodu. Nie ufaj też jego opisowi stanu drzewa:
w dwóch raportach z rzędu twierdził, że widzi „pełny dyf CRLF/LF" i że popsuty `git config`
jest „sprzed mojej pracy" — realny diff wynosił 23 i 33 pliki, a git działał tuż przed jego
przebiegiem.

Pokrewne: [[spark-nie-zbuduje-dotnet-w-wsl]],
[[ng-test-pada-przez-pozostawiony-dev-server]], [[spark-czyta-agentsmd-jako-wlasny-tryb-pracy]]

## Uzupełnienie 2026-09-14: w WSL nie ma dziś ŻADNEGO Node'a — Spark na FE pisze na ślepo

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
