---
name: powershell-git-commit-f-myslnik-bez-stdin
description: "W PowerShell `git commit -F - @'…'@` NIE podaje here-stringu na stdin — trafia jako pathspec, commit się nie robi; pisz wiadomość do pliku i `git commit -F <plik>`"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 9dbbc71f-0f65-4053-9433-9f36c8048def
  modified: 2026-09-25T17:35:17.257Z
---

`git commit -F - @'...'@` w narzędziu PowerShell: here-string staje się **kolejnym argumentem** (pathspec), nie stdin. Git zwraca `error: pathspec '<cała wiadomość>' did not match any file(s)`, commit nie powstaje, a pliki zostają w indeksie (zmierzone 2026-09-25, ZebraniBE).

**Why:** wiadomości commitów są wielolinijkowe z polskimi znakami i stopką Co-Authored-By; potok przez stdin w PowerShell wymaga `$msg | git commit -F -`, a kodowanie potoku zależy od `$OutputEncoding`.

**How to apply:** wiadomość zapisz do pliku w scratchpadzie (`Set-Content -Encoding utf8NoBOM`) i wywołaj `git commit -F <plik>` / `git merge --no-ff <gałąź> -F <plik>`. Liczenie CR w blobie przez `git show | Out-String` też kłamie (Out-String dokleja CRLF) — EOL sprawdzaj `git cat-file -p HEAD:<plik> | grep -c $'\r'` w bashu. Powiązane: [[powershell-start-process-argumentlist-nie-cytuje]], [[git-bash-sed-i-zjada-crlf]].
