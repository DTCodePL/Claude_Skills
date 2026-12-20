---
name: playwright-cli-pomiar
description: "Playwright CLI wdrożony 2026-10-12 dla workera przeglądarkowego w linii Spark (~3,3× mniej tokenów, ~2× mniej tur niż MCP); Gemini i Codex zostają przy MCP — CLI tam nie działa"
metadata:
  node_type: memory
  type: project
  originSessionId: ccc3253f-6fcd-441e-a398-7a094856e0b7
  modified: 2026-12-20T17:43:21.000Z
---

Pomiar 2026-10-12: Spark `max`, 5 przejść z PoC [[browser-check-narzedzie]] (konto demo właściciela), po 2 przebiegi na ramię, kolejność A1 B1 C1 C2 B2 A2. Wszystkie 30 przejść PASS, a stan końcowy sprawdzony niezależnie.

| ramię | tury | wejście (śr.) | czas (śr.) | pełne snapshoty |
|---|---|---|---|---|
| A — MCP jak w dniu pomiaru (2026-10-12) | 42 / 37 | 2,04 mln | 207 s (263/150) | 16 / 13 |
| B — CLI + instrukcja oszczędna | 18 / 19 | 0,61 mln | 164 s (151/177) | 0 / 0 |
| C — MCP + ta sama instrukcja | 50 / 43 | 1,97 mln | 222 s (255/189) | 0 / 0 |

- Zysk daje **łączenie kilku poleceń CLI w jednym wywołaniu powłoki**: 17–18 wywołań niosło 46–53 polecenia. Samo unikanie snapshotów go nie daje. C zeszło do 0 snapshotów i niższego szczytu kontekstu (51k wobec 73k), ale zrobiło więcej tur (`find` + osobny klik + odczyt), więc suma wejścia wyszła jak w A.
- Łańcuch akcja `&&` sprawdzenie łapie ulotne toasty. W A1 i C1 `wait_for` przyszedł po zniknięciu toastu, a C1 zapisało ponownie. Lokator zamiast refu głośno pada na niejednoznaczności: B1 wykrył dwa przyciski „Zapisz” na `/panel/ustawienia/program`.
- Fakty techniczne: CLI jest w playwright 1.63 z `browser-check` (`npx --no-install playwright cli`) i działa na tym samym silniku co MCP. Jawne `snapshot` **wkleja drzewo** w obu narzędziach, a snapshot po akcji idzie do pliku w obu. Stały skrypt: `Claude_Skills/browser-check/pwcli` (z WSL woła `node.exe` Windows wprost, nie `cmd.exe` — cudzysłowy i polskie znaki przechodzą). CLI domyślnie działa headless.
- **Linie (sondy 2026-10-12):** Spark i Git Bash — sesja `-s=` żyje między wywołaniami powłoki. **Gemini — nie:** `agy` po każdym `run_command` zabija drzewo procesów razem z demonem sesji (`Browser '<s>' is not open`). **Codex — nie:** piaskownica `workspace-write` daje `EPERM` na `%LOCALAPPDATA%\ms-playwright` (`daemon\`, potem `b\`); `PWTEST_DAEMON_SESSION_DIR` przenosi tylko rejestr sesji. Obie linie zostają przy MCP z `--isolated`. `pwcli.cmd` usunięty — nie miał konsumenta.
- Pułapki stanowiska: worktree w scratchpadzie przekracza MAX_PATH (FE ma głębokie ścieżki), więc użyj krótkiej ścieżki. Start BE uruchamia DbUp, więc przy cudzej, niescommitowanej migracji BE stawiaj z worktree na `HEAD`, na innym porcie (FE `API_TARGET`).

**Why:** właściciel pytał, czy Playwright CLI obniży koszt i czas pracy w `/implement-ado-feature-zebrani`; po pomiarze zdecydował „wdrażaj jako domyślne… pamiętaj o Jev”. Publiczne „4× mniej” dotyczyło starych wersji MCP, a ten pomiar to lokalny dowód.

**How to apply:** wdrożone 2026-10-12 (skill Zebrani 5.21 Faza 3, reguła 15, wspólna sekcja routingu, `browser-check/CLI-WORKER.md`). `browser-check` z Jev zostaje pierwszym krokiem; worker przeglądarkowy wchodzi dopiero po nim (`NEED_FALLBACK`, niewyjaśniony FAIL, interakcja spoza scenariusza, błąd czysto wizualny). Różnica kosztu przemawia za Sparkiem przy kwalifikacji, ale nie tworzy stałej trasy. Próba to n=2 na jednym zestawie przejść — przy kolejnych briefach CLI porównuj tury i tokeny. Gdy `agy` albo piaskownica Codexa się zmienią, powtórz sondę (brief w CLI-WORKER.md, sekcja linii).
