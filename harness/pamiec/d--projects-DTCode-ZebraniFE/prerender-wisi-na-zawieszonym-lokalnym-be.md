---
name: prerender-wisi-na-zawieszonym-lokalnym-be
description: "`npm run build` pada na „Routes extraction was aborted / TimeoutError” (0 tras), gdy lokalny BE :5193 wisi (np. VS w pauzie debuggera) — prerender idzie przez proxy `/api` z `API_TARGET`"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 9dbbc71f-0f65-4053-9433-9f36c8048def
  modified: 2026-09-25T23:54:26.469Z
---

2026-09-26: build ZebraniFE w worktree padał dwa razy z rzędu (`Prerendered 0 static routes`,
`AbortError: Routes extraction was aborted`, `TimeoutError`), choć godzinę wcześniej to samo drzewo
prerenderowało 11 tras. Dowód różnicowy: czysty `main` padał identycznie → nie kod. Przyczyna: backend
użytkownika na `:5193` (Visual Studio) nie odpowiadał (sonda HTTP: timeout 5 s, proces żywy i słuchający),
a ekstrakcja tras przy prerenderze łączy się przez proxy `/api` z `server.ts`, którego cel bierze
`API_TARGET` (domyślnie `http://localhost:5193`, jak `proxy.conf.js`). Z `$env:API_TARGET='http://127.0.0.1:1'`
(martwy port = szybkie ECONNREFUSED zamiast wiszenia) build przeszedł od razu: 11 tras, exit 0.

**Why:** zawieszony (nie wyłączony) lokalny BE wygląda jak regresja buildu; łatwo zacząć szukać winy
w diffie albo zrzucać na obciążenie maszyny.

**How to apply:** przy `Routes extraction was aborted` najpierw sonda `Invoke-WebRequest http://localhost:5193/... -TimeoutSec 5`;
gdy wisi — build z `API_TARGET` na martwy port (walidacja), a do pracy na żywo własny BE w Release na
`:5194` + dev server z `API_TARGET=http://localhost:5194`. Procesu VS użytkownika nie ubijać.
Pokrewne: [[dotnet-zablokowany-debug-buduj-release]], [[prerender-zapieka-origin-lokalnego-serwera]].
