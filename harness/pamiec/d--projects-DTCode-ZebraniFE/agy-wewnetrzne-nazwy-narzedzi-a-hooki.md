---
name: agy-wewnetrzne-nazwy-narzedzi-a-hooki
description: "agy 1.4.x: hooki widzą wewnętrzne nazwy narzędzi (write_file, edit_file, read_file, read_url), nie te z init — matcher po nazwach z init po cichu przestaje działać"
metadata:
  node_type: memory
  type: project
  originSessionId: 5dcf806e-e3f4-489d-8b90-2f1f305b6ba7
  modified: 2026-11-02T10:23:53.071Z
---

Od agy 1.4.x lista `tools` w zdarzeniu `init` podaje nazwy wyświetlane (`view_file`, `write_to_file`,
`replace_file_content`, `read_url_content`, `list_dir`, `grep_search`…), a model, transkrypt, reguły uprawnień
i **hooki PreToolUse** widzą wewnętrzne: `read_file`, `write_file`, `edit_file` (pole `Path`), `read_url`,
`search_web`, `run_command` (pole `CommandLine`, bez zmian). `list_dir`/`grep_search`/`find_by_name` nie są
dostępne dla modelu wcale. Skutek: od ~2026-10-20 do 2026-11-02 strażnik zapisu konta A (`dtcode-guard`)
nie łapał żadnego zapisu, a lista zakazanych nazw konta B — zapisu przy ręcznym `--dangerously-skip-permissions`.
Wykryte dopiero próbą na żywo; naprawione 2026-11-02 (A — nowe nazwy w matcherze i skrypcie, B — lista dozwolonych).

**Why:** zmiana nazw nie dała żadnego błędu — matcher po prostu przestał pasować, testy jednostkowe
strażnika na ręcznych payloadach dalej przechodziły.

**How to apply:**
- Nazwy narzędzi do hooków bierz z `tool_name` w zdarzeniach `step_update` logu przebiegu albo z dziennika
  strażnika — nigdy z `init`.
- Strażnik konta tylko do odczytu: lista dozwolonych (matcher `.*`), nie lista zakazanych.
- **Po każdej aktualizacji agy** sonda na żywo: zapis i edycja w DTCode przechodzą, poza DTCode `deny`
  w `dtcode-guard.log` (A); zapis/powłoka/edycja `deny` z flagą (B, `dtcode-guard-ro.log`).
- Własny katalog agy `~/.gemini/antigravity-cli/brain/<rozmowa>/scratch` strażnik A odrzuca (tak było przed
  regresją) — agy przechodzi na inne miejsce, przebiegi kończą się normalnie.
- Powiązane: [[gemini-konto-b-w-wsl]], [[antigravity-agy-pulapki-trybu-bez-interfejsu]].
