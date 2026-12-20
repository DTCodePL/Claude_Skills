---
name: gemini-konto-b-w-wsl
description: "Konta Gemini: A Windows (zapis, MCP), B WSL gemini2 (tylko odczyt, Hydrogen i od 19.12 Helium, bez WWW od 16.12, wróciło 2.12 z adresu dawnego C); C nie istnieje; read domyślnie B; pułapki: logowanie podsuwa inne konto, wsl -- rozwija $, Git Bash psuje /home"
metadata:
  node_type: memory
  type: project
  originSessionId: 5dcf806e-e3f4-489d-8b90-2f1f305b6ba7
  modified: 2026-12-20T17:43:29.386Z
---

Od 2026-11-02 Gemini ma dwa konta Google AI Pro: **A** — `agy` natywnie na Windows (token w Menedżerze
poświadczeń Windows, jeden na użytkownika, więc drugie konto na tym samym użytkowniku nadpisałoby A),
**B** — WSL `Ubuntu`, użytkownik Linuksa `gemini2` (bez hasła/sudo, home 700), token w pliku `600`,
wyłącznie odczyt (hook `dtcode-guard-ro.sh` — od 2026-11-02 lista dozwolonych narzędzi odczytu, reszta `deny`).
Konta są właściciela i opłacane osobno.

**Historia kont:** 2026-11-24 na `agy` Windows (A) właściciel zalogował nowe konto z Gemini 4, a dawne A
przeszło na C (WSL `gemini3`). Rano 2026-12-02 B i C uznano za utracone i usunięto użytkowników `gemini2`
i `gemini3`. Po południu 2026-12-02 właściciel: „nie potrzebnie usunęliśmy”. Adres dawnego C wrócił jako **B** — użytkownik `gemini2` odtworzony skryptem (`~/.claude/kopie/2026-12-02/gemini2/`),
`agy` 1.5.22, ta sama konfiguracja tylko do odczytu. **Konto C nie istnieje** (`wsl-c` wypadło z wrappera).
Tożsamość konta sprawdzaj hashem adresu z `applyAuthResult` (A ≠ B), nie po prefiksie — adresy zaczynają
się tak samo.

**Modele na B:** od 2026-12-02 wyłącznie Hydrogen (`low`–`xhigh`); od 2026-12-19 także Helium (`low`–`xhigh`), bez Neona. Właściciel sądził, że to konto ma też
Neona — `agy models` po zalogowaniu pokazał tylko Hydrogen; przy następnej takiej deklaracji sprawdź
`agy models` jako `gemini2`, zanim zmienisz wrapper. Lista tylko-A (`$GeminiOnlyAModelPrefixes`): Neon,
Carbon, Orchestrator, Claude Opus/Sonnet 5.5 — bez `-GeminiHost` idą na A także przy odczycie. Domyślny
model wrappera: `gemini-helium-low` (jest na obu kontach; do 2026-12-19 był to `gemini-4-hydrogen-low`).

**Why:** właściciel chciał wykorzystać oba abonamenty „w bezpieczny sposób”, a potem (2026-11-02): wszystko,
co umie B, ma iść najpierw na B, żeby pula A została na zadania, których B nie zrobi. Bany Google 2026
dotyczyły narzędzi firm trzecich i rotacji kont, więc: tylko oficjalne `agy`, wrapper nigdy nie przełącza kont sam.

**How to apply:**
- **Konto wybiera wrapper, nie pamięć architekta** (od 2026-11-02): bez `-GeminiHost` `-Access read` → B,
  `write` → A. Odczyt na A tylko z `-GeminiPowod "B zablokowane do HH:MM"` / „B 3×503” / „MCP …”.
  Brief ma zwykłe ścieżki Windows — wrapper tłumaczy je dla B (ścieżkę ze spacją ujmij w backticki).
  Wrapper odrzuca brief przed startem (`linia N: sciezka ze spacja poza backtickami`) także wtedy, gdy
  za ścieżką bez spacji stoi tekst w nawiasie (`D:\…\ZebraniFE (napisy: …)`) — bierze go za ciąg dalszy
  ścieżki. Każdą ścieżkę bezwzględną w briefie dla B dawaj w backtickach, jedną na pozycję listy
  (zmierzone 2026-11-09, PBI #2873: dwa odrzucone starty recenzji QA).
  Każdy 429 trafia do `~/.claude/limity/gemini-konta.json` i do `[pule]` (`Gemini: A …, B …`); wrapper
  odmawia startu na zablokowanym koncie i podaje gotowe polecenie dla A. Ręczne sprawdzanie blokad
  i przepisywanie ścieżek na `/mnt/d/…` jest zbędne.
- Na B model nie ma listowania ani grepa (tylko `read_file`); `search_web` i pobieranie stron w trybie bez okna są odrzucane (od 2026-12-16) — brief podaje
  dokładne ścieżki plików; materiał spoza `D:\projects\DTCode` kopiuj do `_robocze`.
- Logowanie B od nowa: adres z `agy` otwierać w **oknie prywatnym** — przy pierwszym logowaniu zwykłe okno
  podsunęło konto A. Zawsze sprawdź `applyAuthResult: email=` w `~gemini2/.gemini/antigravity-cli/log/cli-*.log`.
- Z Git Bash: `MSYS_NO_PATHCONV=1 wsl.exe -d Ubuntu -u gemini2 -e bash -c '…'` — bez zmiennej Git Bash psuje
  `/home/…`, a `wsl.exe -- …` przepuszcza przez powłokę Linuksa, która rozwija `$`. Pliki w home `gemini2`
  zmieniaj jako root (`wsl -u root`) skryptem z pliku — `rm` w napisie blokuje PowerShell.
- Mechanika: skill `external-workers` › „Konto B — WSL”. Powiązane: [[gemini-pula-tygodnia-przy-zablokowanym-muse]].
