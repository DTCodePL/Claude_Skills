# Koszt i effort — mechanika per silnik

Rdzeń: `SKILL.md`. Ten plik opisuje, **jak liczy się koszt**, nie który silnik wybrać:
parę model/effort wybiera per brief architekt wg reguł routingu z globalnego `CLAUDE.md`
(brak stałej kolejności silników i stałego przelewu na Codexa; po blokadzie hooka,
komunikacie o limicie albo realnym niepowodzeniu architekt odczytuje stan artefaktów i
ponownie kwalifikuje kandydatów per brief; bez stałego fallbacku, a przy braku bezpiecznej
linii — stop i blokada). Dawne odczyty AA (II, koszty zadań, widełki Plusa) są w
`D:\projects\DTCode\Claude_Skills\docs\routing-historia.md`, sekcja „external-workers —
historia przeniesiona 2026-12-20”.

## Abonamenty liczą inaczej — effort nie jest jedną gałką

| Silnik | Co liczy abonament | Mechanika kosztu |
|---|---|---|
| Muse | tokeny / 5 h | effort **kosztuje** (tokeny) |
| Codex | „wiadomości” / 5 h | jednostka wyświetlania, nie rozliczenia — **waga wiadomości rośnie z modelem, kontekstem i effortem** (oficjalna strona cen); nazwy effortów u różnych dostawców nie są równoważne |
| Gemini | tokeny, osobne grupy „Gemini Models” i „Claude and GPT models”, okno 5 h i tydzień, osobno per konto | koszt tokenów: model (token Helium kosztuje połowę Neona), potem effort (szczegóły: `gemini.md`) |
| Claude | tokeny × cena | effort **i** model kosztują — subagent tylko jako nazwany agent z `~/.claude/agents/` (ma `effort:`) |

Zasady czytania kosztu:

- **Cena tokenu nie mówi, ile kosztuje zadanie** — porównuj koszt zadania ze strony modelu
  na AA (ten sam II może kosztować wielokrotnie więcej przez liczbę tokenów wyjścia).
- Z liczb nie wyciągam procentu limitu subskrypcji ani stałej kolejności silników.
- Codex jest pełnoprawnym kandydatem per brief; stałych przydziałów
  model-effort → rodzaj zadania nie ma.

## Muse — kalibracja kosztu

Pula Muse: okno 5 h i limit tygodniowy z resetem w poniedziałek 00:00 UTC (limity i
429: `muse.md`). Kalibracja (reguła 8, pomiar 2026-11-04): przebieg Wondera kosztuje
≈ 3,2 % tygodnia, Muse Spark `max` ≈ 0,045 %, tydzień ≈ 100–115 $ po cenniku. Koszt
przebiegu liczysz z `payload.event.usage` zdarzeń `model_completed` (`input_tokens`
zawiera `cache_read_tokens`). Ceny za 1M tokenów (cache / wejście / wyjście): Spark
contributor 0,002 / 0,10 / 0,20 $, standard 0,15 / 1,25 / 4,25 $; Wonder 1.0 zawsze
standard 0,20 / 4,00 / 20,00 $ (sufiks `-contributor` go nie obniża).

## Zużycie tokenów per przebieg

Dane leżą już na dysku — transkrypty Claude Code, rollouty Codexa i sesje Muse — ale
rozproszone po trzech silnikach i formatach. Skill `implement-ado-feature-zebrani` domyka
to raportem:

- `token-report.py start` w Fazie 1b zakłada marker zadania (numer PBI/Buga → lista sesji
  Claude'a);
- `token-report.py report` w Fazie 6 liczy z tych zapisów zużycie per silnik → per model →
  sumy.

Kluczem łączącym marker z konkretnym przebiegiem Muse, Codexa albo Gemini jest
`workerSessionId` z rekordu stanu wrappera (Muse: `--session-id` nadany przez wrapper;
Codex: id wątku z bannera `session id:`; Gemini: `conversation_id` ostatniego zdarzenia
`result`). Bez niego dany przebieg trafia do raportu jako ostrzeżenie z zerowym
zużyciem, nie jako cichy brak.
