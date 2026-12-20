---
name: gemini-b-bez-wyszukiwania
description: Gemini konto B (WSL) nie ma uprawnienia do wyszukiwania w sieci — research z search_web pada od razu (exit 3)
metadata:
  node_type: memory
  type: project
  originSessionId: 8f1a9acd-9041-4097-9ca0-cb54e3187265
  modified: 2026-12-09T13:38:04.316Z
---

Konto B Gemini (WSL, `gemini2`) ma w uprawnieniach tylko `read_file` i `read_url(*)`. Narzędzie `search_web` wymaga uprawnienia `custom` (WebSearch), którego tryb bez okna nie zatwierdzi: przebieg kończy się po ~16 s pustą odpowiedzią i exit 3 (sprawdzone 2026-12-09 na Hydrogen `high`).

**Why:** konfiguracja B celowo ogranicza narzędzia do odczytu; reguły na wyszukiwanie nie dodano. Zmiana `settings.json` konta `gemini2` to decyzja Damiana.

**How to apply:** research z wyszukiwaniem nie idzie na B. Na B tylko research z podanymi adresami URL (sam `read_url`). Research z wyszukiwaniem → Codex (`-Passthru '-c','web_search="live"'`), Muse Spark (wbudowane web_search/web_fetch) albo Gemini A. Powiązane: [[gemini-architekt-workerzy-w-tle]].
