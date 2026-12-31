---
name: workerzy-indeks
description: "Spark, Codex i subagenci Claude — pułapki wrappera i WSL, zasady pisania briefów, zużycie tokenów"
metadata:
  node_type: memory
  type: reference
  originSessionId: f5a4ad11-8739-4369-8fdb-9e0bc621745b
  modified: 2026-11-24T14:21:47.752Z
---

Podindeks MEMORY.md — jedna linia na wpis; pliki leżą w tym samym katalogu.

- [Nie awansuj jednego pomiaru na regułę](brief-nie-awansuj-jednego-pomiaru-na-regule.md) — 7x; podawaj wzór i kryterium, nie wynik
- [Polska odmiana psuje niezmienniki tekstowe](brief-polska-odmiana-psuje-niezmienniki-tekstowe.md) — „wspólna” bywa jednej
- [Premisy o cudzych dokumentach sprawdzaj w pliku](brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku.md) — połowa defektów planów
- [Skrypt przed audytem agentowym](skrypt-przed-audytem-agentowym.md) — agenty widzą sprzeczności, skrypty martwe linki
- [Spark obcina plik reguł powyżej 64 kB](spark-obcina-plik-regul-powyzej-64kb.md) — exit 0; rozmiar liczy się po obramowaniu
- [Audyt markdownu musi wyciąć bloki kodu](audyt-markdownu-musi-wyciac-bloki-kodu.md) — ``` paruje się; bramka nic nie sprawdza
- [Wykonawca może zlecić zadanie dalej](wykonawca-moze-zlecic-zadanie-dalej.md) — raport o briefie to nie wynik; sprawdź git status
- [Sygnał końca subagenta async](claude-sygnal-konca-subagenta-async.md) — tool_result od razu; szukaj task-notification
- [Muse natywnie na Windows](muse-natywnie-na-windows.md) — -MuseHost windows, zawsze --no-foreign-personal-context; WSL awaryjnie; otwarte punkty sondy G4
- [Spark buduje .NET tylko przez cmd.exe](spark-nie-zbuduje-dotnet-w-wsl.md) — w WSL brak SDK; od 2026-09-28 interop (`-Access write`) buduje .slnx i testy SQL; stash pop, przebuduj — dotyczy -MuseHost wsl
- [Spark w WSL psuje windowsowe drzewo](spark-w-wsl-psuje-windowsowe-drzewo.md) — esbuild linuksowy, git config rozwalony — dotyczy -MuseHost wsl
- [Spark (host WSL) nie zapisze pliku poza workspace](spark-nie-zapisze-poza-workspace.md) — /mnt/c read-only; raport w /tmp; od 2026-09-28 też NIE CZYTA spoza workspace'u → brief kontynuacji skleja treść, nie linkuje — dotyczy -MuseHost wsl
- [Klauzula stopu musi być zawężona](brief-klauzula-stopu-musi-byc-zawezona.md) — worker blokuje raport na numerze ustępu
- [codex exec review --uncommitted bez własnego polecenia](codex-exec-review-uncommitted-bez-promptu.md) — flagi się wykluczają
- [`-Mode review` gubi format macierzy 4c](codex-review-gubi-format-macierzy.md) — komentarze P0–P3 zamiast macierzy; brak liczb `zgodne`
- [Brief musi zakazywać ubijania procesów](brief-zakaz-zabijania-procesow.md) — MSB3027 = zgłoś PID, nie Stop-Process
- [Przejęcie sesji Codexa z rollout JSONL](codex-przejecie-sesji-z-rollout-jsonl.md) — ~/.codex/sessions
- [Playwright MCP dzieli kartę między agentami](playwright-mcp-dzieli-karte-miedzy-agentami.md) — subagenci jednej sesji kolidują; tester tylko Vitest/xunit, pomiary: browser-check albo Spark pwcli
- [Zużycie tokenów trzech silników leży na dysku](zuzycie-tokenow-trzech-silnikow-na-dysku.md) — token-report.py; dedup requestId; Codex input zawiera cached; review liczy w wątku-dziecku; katalogi dni wg czasu lokalnego
- [Konta Gemini A/B (WSL gemini2)](gemini-konto-b-w-wsl.md) — B wróciło 2.12 (adres dawnego C), Hydrogen + Helium (od 19.12), tylko odczyt, bez WWW (od 16.12); C nie istnieje; logowanie w oknie prywatnym; `-e` nie `--`
- [WorkerBoard: instalacja i paczka](workerboard-instalacja-i-paczka-pulapki.md) — install.ps1 tylko z -SkipDeploy; sprawdź listę plików .vsix przed instalacją
- [API Artificial Analysis: endpoint, klucz, pola](aa-api-coding-index-nowych-modeli-opoznia-sie.md) — od 05.11 `/api/v2/language/models/free` (stary = 410); klucz w `~/.claude/sekrety`; CI zawsze null, koszt zadania w API
- [Opus implementuje wysoką stawkę](opus-wykonawca-wysokiej-stawki.md) — wykonawca-opus xhigh; od 2026-09-28 tylko pliki z niezmiennikiem, ekrany → Sonnet; Gemini bez wysokiej stawki
- [Tabela Prettiera w AGENTS.md to spacje](tabela-prettiera-w-agents-md-to-spacje.md) — 8,4 kB dopełnienia, CI czerwone od 24.09; role jako lista, BE CRLF
- [Gemini-recenzent zgaduje nazwy plików](gemini-recenzent-zgaduje-nazwy-plikow.md) — `.component.ts` → powłoka → pusta tura; dokładne ścieżki + zakaz poleceń
- [Gemini-recenzent zmyśla testy i linie](gemini-recenzent-zmysla-testy-i-linie.md) — RT1 #2694: 2 z 5 znalezisk zmyślone; grepuj KAŻDE znalezisko, żądaj cytatu z linią; 4c #1690: czysty werdykt 0,99 ze zmyślonymi ścieżkami — sprawdź twierdzenia „zgodne”; QAS #1665: „poprawny 1,0” bez czytania pliku — recenzja QAS do Codexa z dowodem odczytu
- [Gemini w ADO zmyśla nazwy kodu](gemini-ado-zmysla-nazwy-kodu.md) — #2694 ADO-1G: kolumny, tabele, klasy, link Figmy; grepuj każdą nazwę
- [Recenzent zgłasza celową decyzję jako defekt](recenzent-zglasza-celowa-decyzje-jako-defekt.md) — P2 odstępu SMS cofnięte; przed przyjęciem zmiany wspólnej ścieżki szukaj intencji w DbDiagram/komentarzach
- [Host testowy w osobnych plikach](brief-host-testowy-w-osobnych-plikach.md) — lint zakazuje inline `template:` także w specach; brief obejmuje `*-test-host.{ts,html,scss}`
- [Playwright: pobranie zrywa kartę](playwright-mcp-pobranie-pliku-zrywa-karte.md) — dowodzi unit test
- [Zrzut wykonawcy obejrzyj](zrzut-wykonawcy-trzeba-obejrzec.md) — raport „potwierdził” pusty arkusz
- [Próba fal — dane per etap](proba-fal-rownoleglych-dane.md) — ocena zamknięta
- [Limity Claude'a: hook](limity-claude-hook-automatyczny.md) — progi w limity-hook.mjs; sesja pracuje do 99 % okna 5 h
- [Pomiar zużycia 2026-09-28](pomiar-zuzycia-claude-2026-09-28.md) — Opus + długi kontekst
- [Mechanik a gałęzie i18n](mechanik-psuje-przenoszenie-galezi-i18n.md) — przenoś skryptem
- [Nie blokuj mocnego wykonawcy](nie-blokuj-mocnego-wykonawcy-na-zapas.md) — furtka [konieczny]
- [Wspólna sekcja routingu](wspolna-sekcja-routingu-we-wszystkich-projektach.md) — generator reguly.py i harness w Claude_Skills (od 20.12)
- [Nowe ID modelu Claude wymaga klienta](nowe-id-modelu-claude-wymaga-klienta.md) — 2.1.353 odrzucał 5.6 (`unrecognized_model`); trzy klienty: VS Code Insiders, desktop, npm; test bez `--bare`
- [Strażnik kontekstu subagentów](straznik-kontekstu-subagentow.md) — 300k/450k → przekazanie
- [Rozpoznanie Figmy zjada kontekst](brief-figma-rozpoznanie-zjada-kontekst.md) — podawaj node id
- [Gemini: Figma MCP jako `figma_figma`](gemini-figma-mcp-nazwa-serwera.md) — sonda 20.12 OK po logowaniu; w briefie nazwy narzędzi bez serwera
- [Jev / TypeSafe SDK: fakty](jev-typesafe-sdk-fakty.md) — ~260 ms, 0,042 $/Mtok, tylko choice
- [browser-check: matrix + flows z Jev](browser-check-narzedzie.md) — PoC 8× szybciej; integracja = zgoda
- [Playwright CLI vs MCP — pomiar](playwright-cli-pomiar.md) — wdrożone 2026-10-12 w linii Spark (~3,3× mniej tokenów); Gemini i Codex zostają przy MCP
- [Bramka Codex równolegle wyczerpuje Plus](codex-bramka-rownolegla-wyczerpuje-okno-plus.md) — Astra `max` nie mieści się w Plusie; bramka = Astra `high` od 22.12
- [token-report zaniżał output Claude'a](token-report-zanizal-wyjscie-claude.md) — do 05.10 pierwsza linia żądania
- [Linia Muse: Wonder drogi, Spark contributor tani](muse-wonder-dostepny-power-usage.md) — od 2026-10-25: Wonder bez trybu contributor; Full tylko high-stakes, od 11-01 limit 10/tydz. i 3/dzień egzekwuje wrapper (-WonderPowod); KOREKTA 11-01: Spark ≈ 0,07 % tygodnia, nie 0,5 %
- [Pomiar czterech pul 2026-11-01](pule-silnikow-pomiar-2026-11-01.md) — wagi licznika Claude, odczyt Codexa przez app-server, darmowy reset do 30.11, Google AI Pro wygląda na próbne, nie kupować 2. licencji
- [Długi raport Gemini = failed](gemini-dlugi-raport-przerywa-przebieg.md) — exit 3 „output token limit”, plik zapisany; limit raportu 40 linii; sprawdź artefakt przed powtórką
- [Pula Gemini przy zablokowanym Muse](gemini-pula-tygodnia-przy-zablokowanym-muse.md) — 429 tygodnia po ~110 przebiegach w 4 dni; oszczędzaj Gemini na autora QA Sphere
- [pwcli fill ujawnia hasło](pwcli-fill-ujawnia-haslo.md) — CLI odsyła kod z wartością jawnie; logowanie przez stan sesji od architekta
- [pwcli: atrybuty ciasteczek i restart przeglądarki](pwcli-ciasteczka-i-restart-przegladarki.md) — flagi z cookie-get, nie cookie-list; restart = open --profile; surowe wyjście w session.jsonl
- [pwcli: demon blokuje katalog roboczy](pwcli-demon-blokuje-katalog-roboczy.md) — przed sprzątaniem _robocze `pwcli -s=<nazwa> close`; szukaj cliDaemon.js
- [worker-run: fałszywe „usuniety” przy -Repo w podkatalogu git](worker-run-repo-w-podkatalogu-falszywe-usuniety.md) — Dokumentacja\Zebrani; sprawdzaj git status
- [Muse windows: pusty raport w konsoli](muse-windows-pusty-raport-konsoli.md) — raport w session.jsonl; najpierw lista zmian repo
- [Gemini w odczycie: bez poleceń powłoki](gemini-odczyt-bez-polecen-powloki.md) — `git show` w briefie = pusty przebieg, exit 3; diff plikiem .patch; 2× 21.12 (#3878, #3623) — nie skracaj zakazu z szablonu
- [Gemini-recenzja Figmy bez pikseli](gemini-recenzja-figmy-bez-probkowania-pikseli.md) — bez zakazu 187 kroków próbkowania i brak raportu
