---
name: aa-api-coding-index-nowych-modeli-opoznia-sie
description: "Artificial Analysis API do routingu silników: endpoint /api/v2/language/models/free (stary /data/* = 410 od 05.11), klucz i pola; Coding Index zawsze null, koszt zadania już w API — porównuj Intelligence Index i koszt zadania"
metadata:
  node_type: memory
  type: reference
  originSessionId: f5a4ad11-8739-4369-8fdb-9e0bc621745b
  modified: 2026-11-24T14:16:36.358Z
---

Dane do routingu silników biorę z **Artificial Analysis API**:
`GET https://artificialanalysis.ai/api/v2/language/models/free?page=N` z nagłówkiem
`x-api-key: aa_VWEcKsAOWeGWbMYJxAsFOCejTJrAFvro` (klucz od 2026-11-24). Od 2026-09-30, z wyboru
Damiana po ostrzeżeniu, klucz jest jawnie w globalnym `~/.claude/CLAUDE.md`
(skille `implement-ado-feature-*` odsyłają do niego zamiast literału) — nie traktuj go jako sekretu do ukrywania. Potwierdzone ponownie 2026-10-04 („mało istotny klucz, niech zostanie”) po tym, jak Codex podmienił go na nieistniejącą zmienną `ARTIFICIAL_ANALYSIS_API_KEY` — przywrócony literał; nie zgłaszaj go jako wycieku ani nie zamieniaj na zmienną.

- **2026-11-05 AA wyłączył `/api/v2/data/*` (HTTP 410)** — migracja:
  `artificialanalysis.ai/data-api/migrate-v2-data`. Nowy klucz jest darmowy:
  `/api/v2/language/models` (Pro) daje 403, `/free` daje 200, strony po 200
  rekordów (`pagination.has_more`, 2026-11-24: 4 strony).
- Rekord `/free` (sprawdzone 2026-11-24): `id`, `name` (np. „Claude Opus 5.5
  (Max, Default Fallback)”), `slug`, `release_date`, `model_creator`,
  `evaluations` (`artificial_analysis_intelligence_index`, indeksy dziedzinowe;
  `artificial_analysis_coding_index` i `…_agentic_index` zawsze `null` — AA już
  ich nie publikuje; **brak Terminal-Bench i SciCode**),
  `artificial_analysis_intelligence_index_cost.cost_per_task.total_cost`
  (**koszt zadania jest już w API**), `pricing` (input, output, cache hit/write;
  bez blended), `performance` (do 10.12.2026) i `performance_v3`. Każdy effort
  to nadal osobny rekord (`gpt-6-1-sol-high`, `claude-sonnet-5-5-medium`).
  „Indeks myślenia" ze starszych wersji routingu = Intelligence Index (II).

- **TB4 i SciCode bez przeglądarki (2026-11-24):** `curl -A "Mozilla/5.0"
  https://artificialanalysis.ai/evaluations/terminalbench-4-0` (~1 MB), po
  zamianie `\"` na `"` rekordy niosą `"slug","name","shortName"` i pola
  `terminalBench40`, `scicode`, `terminalBench21` — **tylko najwyższy wariant
  każdego modelu, ~28 modeli** (bez rozbicia na efforty). Strona modelu
  (`/models/<slug>`, ~250 kB) jest już renderowana po stronie klienta i nie
  niesie liczb — rozbicie per effort wymagałoby przeglądarki.

Punkty niżej o CI, TB i koszcie ze strony modelu opisują stare API (do 2026-11-04).

- **Coding Index nowych modeli przychodzi z opóźnieniem.** 2026-09-23 Opus 5.5
  (od 09-17), GPT-6 Sol i Luna (od 09-22) miały CI = `null` przy gotowym II —
  brakowało Terminal-Bench. Odtworzone na modelach z kompletem danych:
  **CI ≈ (2·TB 2.1 + SciCode)/3** (±0,2 dla Opus 5, Fable 5.1, Sol 5.6,
  Sonnet 5, Luna low). Bez TB CI nie da się policzyć.
- **Koszt zadania i liczba tokenów wyjścia są tylko na stronie modelu**
  (`artificialanalysis.ai/models/<slug>`, WebFetch działa), nie w API. To one
  pokazują gadatliwość: Opus 5.5 `max` 5,98 $ na zadanie (260 M tokenów) wobec
  Opus 5 `max` 5,86 $ (140 M) mimo tokenu tańszego o 20 %.

- **Równy II ≠ równy koszt — nigdy nie zgłaszaj kandydata do zamiany po samym
  II.** 2026-09-30 zasugerowałem Sonneta 5.5 `max` zamiast Opusa 5.5 `xhigh`
  („56,0 = 56,0 przy tokenie 2× tańszym”); Damian od razu zapytał o zużycie
  tokenów — Sonnet `max` 410 M tokenów wyjścia wobec 100 M, 7,62 $ wobec 3,46 $
  na zadanie. Najpierw koszt zadania ze strony modelu, dopiero potem wniosek.
- **Audyt routingu = pełna macierz, nie sprawdzanie zdań.** 2026-09-30
  sprawdziłem koszt zadania tylko dla modeli z poprawianych zdań; Damian:
  „przeanalizowałeś wszystkie… czy z pamięci lecisz?” — pominięte były m.in.
  Sonnet 5.5 `xhigh`, Opus `low`/`medium`, Spark `max`, Gemini `medium`.
  Macierz robi Spark (brief `scratchpad/brief-macierz-kosztow.md`: każdy
  rekord rodzin z czterech abonamentów, koszt i tokeny ze strony modelu
  z cytatem źródła, `brak` zamiast zgadywania; ~12 min) — waliduję na
  wartościach znanych wcześniej. Wynik 09-30: Opus 5.5 wypiera Sonneta 5.5
  z granicy efektywności poza `high` (liczby w globalnym `CLAUDE.md`).

- **2026-10-12: Terminal-Bench 4.0 (`terminalbench_v4_0`) jest w API dla
  wszystkich naszych modeli**, starych i nowych; CI i TB 2.1 modeli od 09-17
  nadal `null`, a TB 2.1 był nasycony (0,83–0,91). Porównuj agentowe kodowanie
  na TB4 wprost — formuła CI z TB 2.1 do niego nie pasuje.
- **Koszt zadania ze strony modelu bez WebFetcha:** `curl -A "Mozilla/5.0"`
  na `artificialanalysis.ai/models/<slug>` (~1,4 MB HTML), w osadzonym JSON
  (po zamianie `\"` na `"`) pole `"intelligenceIndexCostPerTask":{"cost":{"total":…,"input":…,"output":…}`
  i `"intelligenceIndexTimePerTask"`. Strona wariantu (np. `-xhigh`) niesie
  rekord własny i rekordy porównawcze wariantów `max` innych modeli — własny
  dopasuj po `"intelligenceIndex"` równym II z API (±0,06). Skrypt i wyniki
  2026-10-12: scratchpad sesji b5072f54 (`aa-pages/`, `aa-costs.json`).
- **Koszt zadania zmienia się bez nowego modelu** — 2026-10-12 AA przemierzył
  Sonneta 5.5 (`high` 1,08 → 0,88 $, `max` 7,62 → 5,46 $). Przy każdym
  audycie pobieraj koszty na nowo, nie przepisuj z poprzedniego.

**Why:** routing z 2026-09-16 stał na CI na 1 $; przy aktualizacji z 09-23 trzy
nowe modele nie miały CI i porównanie wyszłoby na pustych polach.

**How to apply:** przy aktualizacji routingu zapisz pełny JSON do scratchpada
i sprawdź CI nowych modeli; gdy `null` — porównuj II i koszt zadania,
a w dokumentach oznacz CI jako niepoliczony i dopisz do „Do sprawdzenia".
Powiązane: [[codex-wiadomosc-wazy-tyle-ile-effort]],
[[brief-nie-awansuj-jednego-pomiaru-na-regule]], skill `external-workers`.
