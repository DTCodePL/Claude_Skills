---
name: narzedzia-powloka-be-indeks
description: "Pułapki PowerShella, Git Basha, gita, dotnet/xunit, T-SQL, QuestPDF i GitHub Actions — podindeks MEMORY.md"
metadata:
  node_type: memory
  type: reference
  originSessionId: ccc3253f-6fcd-441e-a398-7a094856e0b7
  modified: 2026-11-16T15:29:57.895Z
---

Podindeks MEMORY.md — jedna linia na wpis; pliki leżą w tym samym katalogu.

- [Heredoc w Bashu zjada `\`](bash-heredoc-zjada-odwrotne-ukosniki.md) — JSON i ścieżki psute
- [Start-Process -ArgumentList nie cytuje](powershell-start-process-argumentlist-nie-cytuje.md) — spacja rozpada
- [Git Bash: flagi `/` na ścieżki](git-bash-zamienia-flagi-ukosnika-na-sciezki.md) — `MSYS_NO_PATHCONV=1`
- [Python pod Git Bash bez /tmp](python-pod-git-bash-nie-widzi-tmp.md) — heredoc leci dalej
- [Start-Job ginie z sesją](powershell-start-job-ginie-z-sesja-narzedzia.md) — osobne wywołania
- [worktree remove przez junction](git-worktree-remove-przechodzi-przez-junction.md) — kasuje node_modules
- [Zablokowany bin\Debug → Release](dotnet-zablokowany-debug-buduj-release.md) — MSB3027
- [Mutacja przywrócona Copy-Item zostaje w DLL (4×)](dotnet-przywrocenie-copy-item-zachowuje-mtime.md) — dotknij datę W TYM SAMYM poleceniu
- [Dev server a Select-String -First](dev-server-wiesza-sie-na-select-string-first.md) — loguj do pliku
- [T-SQL zagnieżdża komentarze](tsql-zagniezdzone-komentarze-blokowe.md) — wywala batch 0
- [static readonly DateTime leniwe](xunit-static-readonly-utcnow-beforefieldinit.md) — beforefieldinit
- [ToString daty a kultura](powershell-tostring-format-daty-zalezy-od-kultury.md) — InvariantCulture
- [Pusta vars.* nadpisuje domyślną](github-actions-pusta-vars-nadpisuje-domyslna.md) — pusty łańcuch
- [sed -i zjada CRLF](git-bash-sed-i-zjada-crlf.md) — EOL mierz `git ls-files --eol`
- [IWR: problem+json jako bajty](powershell-iwr-problem-json-jako-bajty.md) — dekoduj UTF-8
- [git commit -F - w PowerShell](powershell-git-commit-f-myslnik-bez-stdin.md) — wiadomość z pliku
- [Sekrety GitHuba przez przebieg](sekrety-github-przenosi-tylko-przebieg.md) — workflow na gałęzi ops
- [Cudzysłowy drukarskie w PS](powershell-cudzyslowy-drukarskie-lamia-polecenie.md) — commit tylko -F
- [QuestPDF: pułapki](questpdf-pulapki-fontu-i-rozstrzelenia.md) — font zmienny, LetterSpacing, kompresja
- [Analizatory BE a kształt DTO](zebrani-be-analizatory-ograniczaja-ksztalt-dto.md) — S107: 7 param.
- [Testy SQL BE bez zmiennej](zebrani-be-testy-sql-pomijane-bez-zmiennej.md) — ZEBRANI_TEST_SQLSERVER
- [BE AGENTS.md bez „jednej deklaracji”](zebrani-be-agents-bez-reguly-jednej-deklaracji.md) — to reguła FE; w briefie BE nie cytuj
- [dotnet format: --include względnie](dotnet-format-include-sciezka-bezwzgledna.md) — bezwzględna ścieżka = exit 0 bez sprawdzenia
- [sqlcmd na PRE: UPDATE z -I](pre-sqlcmd-update-wymaga-flagi-i.md) — Msg 1934, indeksy filtrowane
- [Test zerowania bez zasianego stanu](test-zerowania-wymaga-zasianego-stanu.md) — asercja „0” prawdziwa przed akcją; seed upsertem
- [CI FE: 1 worker, wierne odtworzenie](ci-fe-wierne-odtworzenie-docker.md) — 2 vCPU, docker --cpuset-cpus 2 rdzenie, --memory 8g
- [Nowy wymagany parametr szablonu a kolejka](zebrani-nowy-parametr-szablonu-a-kolejka.md) — render przy wysyłce z PayloadJson → DeadLetter; przed prod obal SELECT-em na PRE (#2668)
- [Scalanie z kopii robocopy: build --no-incremental](scalanie-kopii-robocopy-build-przyrostowy.md) — stare znaczniki czasu → kompilacja przyrostowa pomija zmienione pliki
