---
name: python-pod-git-bash-nie-widzi-tmp
description: Python uruchomiony z Git Basha na Windows nie rozwiązuje ścieżki /tmp — pliki zapisane przez cp/redirect w Bashu są dla niego niewidoczne; użyj ścieżki scratchpadu z dysku C
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6c52a70b-0a26-460e-b541-a263db4e0713
  modified: 2026-09-15T14:43:06.593Z
---

W Git Bashu `/tmp` to alias na `C:\Users\…\AppData\Local\Temp`, ale natywny `python` (Windows)
dostaje literalne `/tmp/...` i rzuca `FileNotFoundError`. Zmierzone 2026-09-15: `cp plik /tmp/a.md`
w Bashu przeszło, `io.open('/tmp/a.md')` w Pythonie padło — a ponieważ heredoc leciał dalej po
błędzie, **commit poszedł z niezamierzoną zawartością** (trzeba było `reset --soft` i powtórzyć).

**Why:** dwa runtime'y, dwa systemy ścieżek; błąd Pythona nie zatrzymuje reszty polecenia `&&`-owanego
tylko wtedy, gdy heredoc jest osobnym poleceniem w łańcuchu — a tak zwykle jest.

**How to apply:** pliki pośrednie zawsze w katalogu scratchpadu (`C:/Users/Damian/AppData/Local/Temp/claude/...`),
przekazanym do Pythona przez zmienną środowiskową; po kroku Pythona sprawdź `print('ok')` ZANIM
pójdzie `git commit`. Patrz też [[bash-heredoc-zjada-odwrotne-ukosniki]] i
[[subagent-commituje-cudze-zmiany-z-drzewa]] (cudze hunki w tym samym pliku — stage'uj selektywnie).
