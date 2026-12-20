# MCP, Figma i przeglądarka — kto co widzi

Rdzeń: `SKILL.md`. Stan 2026-09-24; Figma i Muse 2026-11-26.

| MCP | Claude Code | Codex (`~/.codex/config.toml`) | Muse | Gemini (`~/.gemini/config/mcp_config.json`, konto A) |
|---|---|---|---|---|
| Figma | tak (konektor claude.ai) | tak (wtyczka `figma@personal`, po `codex mcp login figma`) | nie | tak (sonda 2026-11-26) |
| Azure DevOps | tak | nie | nie | tak |
| Playwright | tak | tak | nie | tak |
| Angular CLI | tak | tak | nie | tak (recenzent: 3 narzędzia odczytu) |
| QA Sphere | tak | nie | nie¹ | tak |
| Mikrus | tak | nie | nie | tak |
| filesystem | tak | tak (`d:\projects`) | nie (zbędny) | nie (zbędny) |

**Muse nie ma MCP** (właściciel, 2026-11-26) — powód i konfiguracja: `muse.md`.
Konto B Gemini (WSL) też nie ma MCP — `gemini.md`. Codex ma dodatkowo `node_repl` i
`openaiDeveloperDocs`.

¹ Test casy QA Sphere wysyła, poprawia i weryfikuje skrypt `qas.py` ze skilla
`qasphere-test-generator` (od v1.5, 2026-09-29) — nigdy model; worker pisze tylko plik
podglądu (szablony briefu generatora i recenzenta są w tym skillu).

**Wniosek dla briefów (od 2026-09-24).** Dostęp do MCP ADO, Playwright i Angular
sprawdzasz w tabeli per linia. Figma: Claude (`wykonawca`), Codex albo Gemini 4 Neon —
każdy tylko przy dostępie potwierdzonym w sesji (sonda `whoami`/`get_metadata`). Muse
odpada. Zadanie z makietą (ekran z Figmy, makieta przez `use_figma`) trafia wyłącznie
do już zakwalifikowanej linii z faktycznym dostępem.

**Tokeny.** Tokeny MCP Gemini są kopiami z `~/.claude.json` — przy rotacji tokenu
podmień je w obu miejscach. Nigdy ich nie wypisuj.

## Gemini — konfiguracja MCP

`~/.gemini/config/mcp_config.json`: `angular`, `playwright`, `azure-devops` (stdio
przez `cmd /c npx …`), `qasphere`, `mikrus` (`serverUrl` + `headers`), `figma` (http,
`https://mcp.figma.com/mcp`). Dodawanie: `agy mcp add [--env K=V] [--header "K: V"]
<nazwa> -- <polecenie>`. Sonda 2026-09-24: angular i ADO działają. `agy` nie ma polecenia
logowania MCP — logowanie robi właściciel poza CLI. Serwery startują w każdym przebiegu,
także w trybie read (dłuższy start).

## Figma — mechanika Codexa i Gemini (sondy 2026-11-26)

**Codex.** Figma MCP pochodzi z wtyczki `figma@personal`. Logowanie: `codex mcp login
figma`; po nim `codex mcp list` pokazuje status `OAuth`. Przy `approval_policy =
"never"` wywołanie `use_figma` pada błędem `MCP tool call requires approval, but
approval policy is never` — naprawia to wpis w `~/.codex/config.toml`:

```toml
[plugins."figma@personal".mcp_servers.figma.tools.use_figma]
approval_mode = "approve"
```

Sonda potwierdziła `whoami`, `get_metadata` i `use_figma`. Zrzuty przez `curl` w
piaskownicy: wrapper z `-Passthru '-c','sandbox_workspace_write.network_access=true'` —
do potwierdzenia.

**Gemini.** Serwer `figma` jak wyżej. Wywołanie: `-Engine gemini -Model
gemini-4-neon-<effort> -Access write`. Sonda potwierdziła `whoami`, `get_metadata` i
dostępność `use_figma`. Z `-Access read` agy w trybie bez okna odrzuca każde narzędzie
MCP (`a tool required the "mcp" permission that headless mode cannot prompt for`), więc
Figma w Gemini działa tylko z `-Access write`. Sprawdzenie tylko do odczytu ogranicza
wtedy brief (skrypty odczytu w `use_figma`).

**Muse.** Bez MCP w ogóle, więc także bez Figmy.

## Playwright

- **`--isolated` we wszystkich liniach z MCP** (od 2026-10-07, decyzja użytkownika):
  `~/.gemini/config/mcp_config.json`, `~/.codex/config.toml` i `~/.claude.json` mają w
  argumentach `@playwright/mcp@latest --isolated` (Muse nie ma MCP). Serwer i
  przeglądarka działają po stronie Windows, więc kilka instancji WSL niczego nie
  rozdziela. Bez flagi wszyscy dzielili jeden trwały profil: drugi przebieg dostawał
  `Browser is already in use … use --isolated`. Teraz każdy przebieg ma własny profil w
  pamięci, a równoległe testy nie kolidują. Cena: nic nie przechodzi między przebiegami
  — ani ciasteczka, ani logowanie. **W projekcie z logowaniem brief każe zalogować się
  kontem testowym na początku każdej sesji przeglądarki** i nie zakłada sesji z
  poprzedniego przebiegu.
- **Playwright CLI dla workera przeglądarkowego** (od 2026-10-12, decyzja użytkownika;
  reguła 15 globalnego `CLAUDE.md`) zastępuje MCP tam, gdzie działa. Wywołanie, sekcje
  briefu i pułapki: `D:\projects\DTCode\Claude_Skills\browser-check\CLI-WORKER.md`.
  - **Muse — działa** (`-Access write`): w briefie
    `/mnt/d/projects/DTCode/Claude_Skills/browser-check/pwcli`; wywołanie wymaga
    `-MuseHost wsl -Access write`, bo ścieżka i skrypt są dla WSL (na natywnym hoście
    Windows nie sprawdzone). Skrypt woła `node.exe` Windows wprost (bez `cmd.exe`, więc
    cudzysłowy i polskie znaki przechodzą), sesja `-s=<nazwa>` żyje między wywołaniami
    powłoki. `-Repo` = pusty katalog w scratchpadzie (CLI pisze `.playwright-cli/` w
    bieżącym katalogu). Pomiar: ~3,3× mniej tokenów wejścia i ~2× mniej tur niż MCP.
  - **Gemini — nie** (sonda 2026-10-12): `agy` po każdym `run_command` zabija drzewo
    procesów, także demona sesji CLI, więc kolejne wywołanie dostaje `Browser '<sesja>'
    is not open`. Zostaje MCP.
  - **Codex — nie** (sondy 2026-10-12): piaskownica `workspace-write` blokuje zapis do
    `%LOCALAPPDATA%\ms-playwright` (`daemon\` i `b\`) — `EPERM`. Wewnętrzne
    `PWTEST_DAEMON_SESSION_DIR` przenosi tylko rejestr sesji, nie przeglądarek. Zostaje
    MCP (serwer działa poza piaskownicą).
