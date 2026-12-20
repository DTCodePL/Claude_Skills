---
name: reviewer-trial-log
description: "Dziennik próby recenzentów z reguły 13 (od 2026-09-23) — Gemini na kodzie Sparka, Spark na kodzie Sonneta, porównanie z Solem; etap 1/3 = PBI #2282"
metadata:
  node_type: memory
  type: project
  originSessionId: dae13533-8711-493d-b8d0-07c77ef6daac
  modified: 2026-09-24T09:22:47.410Z
---

Próba z reguły 13 globalnego CLAUDE.md: przez 3 etapy Sol `high` recenzuje cały diff, równolegle Gemini (`gemini-3.8-flash-high`) pliki Sparka, Spark `xhigh` pliki Sonneta. Próbowany przejmuje pliki na stałe, jeśli nie przegapi żadnego P1 Sola i znajdzie ≥ tyle realnych defektów. Po 3 etapach wynik wpisać do reguły 13.

**Etap 1 — PBI #2282 (DTCodeFE, sekcja „Zbudowane w DTCode”, 2026-09-23):**
- Pliki Sparka (komponenty Projects/ProjectCase/ShotLightbox): **Sol** 1 znalezisko (P2 wyścig `close()`↔zdarzenie `close`) — odrzucone (zdarzenie `close` i kliki idą tym samym źródłem zadań, FIFO; modal robi stronę inert). **Gemini** 5: przyjęte 3 — realny defekt `display: grid` na `<dialog>` nadpisujący UA `dialog:not([open]){display:none}` (zamknięty dialog wpadał w przepływ 100vw×100dvh), nazwa dostępna przycisku galerii, reduced-motion strzałek; odrzucone 2 (DestroyRef, pusta tablica shots). **Sol przegapił defekt, który Gemini znalazł → Gemini wygrywa etap.**
- Pliki Sonneta (speci testera): **Sol** 5×P2, przyjęte 4 (spy showModal, asynchroniczne `close`, AXE otwartego dialogu, ponowne otwarcie innego projektu), odrzucone 1 (ładowanie pełnych locale). **Spark** 11 (P0–P3): przyjęte prawie wszystkie (brak weryfikacji natywnego `close()`, strażnik `!open` w zaślepce, Escape, alt/rozmiary obrazu, bąbelkowanie strzałek, sprzężenie rodzica z gridem dziecka, model host→dziecko, zapętlenie klawiatury, snapshot deskryptorów); **merytoryczny błąd Sparka:** twierdził, że spec HTML wysyła `close` synchronicznie (jest kolejkowane). Spark nie wskazał scenariusza „ponowne otwarcie galerii innego projektu” (P2 Sola), ale Sol nie miał żadnego P1 → **Spark przechodzi etap** (więcej realnych defektów).

**Etap 2 — DomSztukiFE, szkielet (commit 229f6e2, pliki Sonneta, zakres konfiguracji):** Sol w zakresie 1 realny (P2 — `RouteScroll` nigdy nie instancjonowany), plus 2×P1 w przeniesionym `cinematic-playback.ts` (poza zakresem Sparka; ten sam defekt jest w DTCodeFE). Spark: 3 realne (brak `strictTemplates`, luki ESLint, luki stylelint), 3 fałszywe P1 (`::development`, `allowedHosts: []`, klucz w historii — wszystkie obalone jednym poleceniem), przegapił `RouteScroll` (P2). **Spark przechodzi.**

**Etap 3 — DomSztukiFE, etap 1 (commit 1e17e58):** pliki Sonneta (pipeline obrazów, narzędzia): Sol 2×P2 (postery niepodpięte — stan pośredni; błędny alt „ropucha jako jaszczurka”). Spark: realne P2 (poster-skip sprawdza 1 z 4 plików, luki ESLint `@Input/@Output`/`standalone`/`animations`, brak `prewatch`), 2 fałszywe P1 (EXIF — 0/42 źródeł; loader — zgodny z planem), przegapił alt. **Spark przechodzi.** Pliki Sparka (motyw): Sol nic; Gemini 2 realne (`.ds-kids` nie przełącza `--p-primary-*`, brak `--p-transition-duration: 0s` pod reduced-motion) i 2 fałszywe P1 (accent=cherry — propozycja złamałaby kontrast; `primitive` — typ zamknięty). Scenariusze filmów (dokumentacja, bez Sola): Gemini znalazł 3 realne P0. **Gemini przechodzi.**

**Wynik po 3 etapach (2026-09-23):** obaj próbowani przejmują swoje pliki — Spark recenzuje diffy Sonneta/Codexa, Gemini diffy Sparka; Sol zostaje dla trudnego researchu i przelewu. Słabość obu: fałszywe P0/P1 (Spark 5 w 2 etapach, Gemini 2) — brief recenzenta musi wymagać weryfikacji scenariusza P0/P1 przed zgłoszeniem, a architekt obala je poleceniem przed triażem.

**Próba researchu na Gemini — zakończona 2026-09-24 (audyt landingu DTCode):** dwa briefy. Techniczny (scroll-driven, View Transitions, OKLCH, WebGL vs wideo) — rzetelny, adresy MDN/web.dev/caniuse, status Firefoksa potwierdzony osobnym WebSearch. Trendy — **warunek powrotu spełniony**: statystyki konwersji („-26% zapamiętywalności”, „18–34% wzrostu”) ze źródłem jako gołą domeną; z 5 sprawdzonych nagród Awwwards 3 prawdziwe (Vooban 2025-07-24, Revelatio 2026-08-12, Studio Namma 2026-05-08), basement.studio to HM z 2020 (nie SOTD 2025), Dapper pod innym adresem. Opisy palet/układów referencji są niesprawdzalnymi dopowiedzeniami. Research rutynowy wrócił na Sola `medium` (reguła 13 zaktualizowana). Audyt kodu na Sparku (xhigh, 306 s) — kompletny, sam zgłosił nieistniejącą ścieżkę z briefu → 1/1 udany.

**How to apply:** przy planowaniu recenzji etapu nie dubluj Sola na pliki Sparka/Sonneta; P0/P1 od Sparka/Gemini weryfikuj faktem (jedno polecenie) zanim uruchomisz poprawkę. Powiązane: [[dtcode-landing-project]].
