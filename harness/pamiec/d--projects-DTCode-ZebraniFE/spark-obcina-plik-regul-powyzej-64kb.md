---
name: spark-obcina-plik-regul-powyzej-64kb
description: "Spark (muse) obcina AGENTS.md powyzej 65536 B kontekstu startowego subagenta, doliczajac ~830 B wlasnego obramowania - i tylko o tym ostrzega, nie przerywa pracy"
metadata:
  node_type: memory
  type: project
  modified: 2026-12-20T17:44:20.065Z
  originSessionId: ee750e37-4084-4057-a297-d24389394902
---

Spark (`muse`) buduje **kontekst startowy delegacji do subagenta** z pliku reguł i ma na niego
**twardy limit 65 536 B**. Powyżej limitu **obcina ogon pliku** i wypisuje wyłącznie ostrzeżenie:

```
muse: warning: rules file at.../AGENTS.md produced 65980 bytes, over the 65536 byte
subagent delegation startup context limit; it will be truncated for this session
```

Przebieg **kończy się sukcesem** (exit 0) i wynik wygląda poprawnie — dokładnie ten tryb awarii,
przed którym ostrzega skill `external-workers` przy pominiętym `--trust-workspace`.

Dwie pułapki w liczeniu:

1. **Liczy się rozmiar po obramowaniu Sparka, nie rozmiar pliku.** Przy `AGENTS.md` o 65 153 B
   Spark zaraportował 65 980 B — dokłada ~830 B własnego nagłówka. Plik był 383 B *pod* limitem,
   a mimo to został obcięty o ~444 B. Dlatego bramka CI stoi na **64 000 B**, nie na 65 536 B.
2. **Obcinany jest ogon**, czyli koniec ostatniej sekcji — w praktyce reguły, których nikt nie
   przegląda, bo są na dole pliku.

Spark ostrzega też, że `.claude/CLAUDE.md` **ignoruje** — dla niego istnieje wyłącznie `AGENTS.md`.
Tak ma być: od 2026-11-05 w Zebrani pełne reguły są w `AGENTS.md`, a `.claude/CLAUDE.md` to odchudzony plik architekta — to już nie są kopie (stan z 2026-09-28, gdy były kopie: cicha rozbieżność oznaczała workerów pracujących wg innej wersji reguł niż sesja główna).

**Limitu Sparka nie da się podnieść** (sprawdzone 2026-09-28 na muse 1.4.0-R4302.1): brak flagi
`muse exec`, klucza `settings.json` (`run.*`, `context.*`, `context_compaction.*`) i zmiennej
`MUSE_*`; stała jest w kodzie. Ucina także główną sesję — delegacja jest domyślnie wyłączona
(`run.subagent_delegation_mode`), a sonda z `AGENTS.md` 80 134 B i tak dostała ostrzeżenie
(„produced 80398 bytes”, obramowanie w 1.4.0 już tylko ~264 B) i widziała znaczniki do ~62 kB,
nie widziała 66/74 kB ani końca. Obejście, gdyby plik musiał urosnąć: rdzeń `AGENTS.md` < 64 kB,
a rzadziej potrzebne części w osobnym pliku, który `AGENTS.md`/brief każe przeczytać narzędziem
(odczyt narzędziem limitu nie ma).

**Codex ma własny, niższy limit** (sprawdzone 2026-09-28 w binarce `codex-cli 0.156.1`):
`project_doc_max_bytes = 32768` domyślnie — czytał tylko pierwsze 32 KiB `AGENTS.md`, po cichu
(ZebraniFE ~połowę). Od 2026-09-28 `~/.codex/config.toml` ma na najwyższym poziomie
`project_doc_max_bytes = 65536`; sonda Luną zacytowała ostatnie zdanie pliku z offsetu ~63,5 kB
(27 101 tokenów przebiegu). Wiążący jest więc znowu tylko limit Sparka. Klucz musi stać przed
pierwszą sekcją `[...]` — niżej TOML przypisze go do tej sekcji.

**Why:** wykryte 2026-09-06 podczas testu integracji trzech silników. Ani Codex, ani żaden
z subagentów Claude'a tego nie zgłosił — ostrzeżenie widać wyłącznie w strumieniu Sparka,
więc czytaj cały jego output, nie tylko końcowy raport.

**How to apply:** czytaj `stderr` Sparka, nie tylko ostatnią wiadomość. Bramka CI trzyma rozmiar
poniżej 64 000 B w obu repozytoriach Zebrani (próg bieżący na 2026-12-20 — ostrzega też `sync-routing.py`) — patrz
[[zebrani-instrukcje-to-dwie-osobne-kopie]].
