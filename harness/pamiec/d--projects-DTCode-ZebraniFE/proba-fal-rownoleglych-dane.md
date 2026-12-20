---
name: proba-fal-rownoleglych-dane
description: "Dane do oceny próby fal równoległych (reguła 14, od 2026-09-24) — per etap i silnik-autor: poprawki po walidacji, defekty z recenzji; ocena po 3 etapach"
metadata:
  node_type: memory
  type: project
  originSessionId: 9dbbc71f-0f65-4053-9433-9f36c8048def
  modified: 2026-09-30T13:41:02.057Z
---

Reguła 14 globalnego CLAUDE.md: Gemini zostaje wykonawcą, jeśli jego briefy nie wymagają więcej poprawek niż briefy Sparka. Ocena po 3 etapach.

**Etap 1 — PBI #2318 (formaty wydruku kuponów QR), 2026-09-25, 2 fale:**
- Gemini (BE profile + API, 2 briefy, natywny `dotnet`): **0 rund korekty**; recenzje Sparka: poprawny 0,85 ×2, tylko P3 (test kolejności `All`, komentarz, test wyprowadzający oczekiwanie z `For`). Wady raportu: podał błędne liczby (odstęp linii cięcia 2,66/3,05 mm zamiast 0,82/1,21 — kod poprawny); obalił 2 przesłanki planu (poprawnie: test v6-H-nie-v4-M niemożliwy, 61 B mieści się w v4-M).
- Spark (FE przycisk/serwis, 1 brief): **1 runda korekty** po recenzji Gemini (2×P1 w specach — w tym jeden z winy planu, 2×P2 strażnik `busy`); speci nie ruszyły w fali 1, bo `ng test --include` kompiluje cały projekt (konsumenci zmienionej sygnatury).
- Sonnet `wykonawca` (FE okno/krok Sukces, 1 brief): **3 rundy korekty** — (1) regresja `disabled` narzucona przez błędny Review Focus planu, (2) fokus po „Anuluj" (znany wzorzec, wykryty Playwrightem) + recenzja, (3) wyścigi mechanizmu fokusu z recenzji Sparka. Zgłosił najcenniejszą przesłankę etapu (decyzja 2026-09-15 o `disabled`).
- Sonnet dokumentacja: 1 runda (3×P1 z recenzji Sparka — akapity README uniwersalne).
- Spark jako recenzent: raz urwał raport (brief 140 KB z wklejonym diffem) — diff podawać ścieżką do pliku i limitować długość raportu.

**Etap 2 — Bug #2331 (fokus po EditBatchDialog), 2026-09-26, 1 brief (bez fali):**
- Sonnet `wykonawca` (FE fix + testy, walidacja w izolowanym worktree): **2 rundy korekty** — (1) luka projektowa „zapis przenosi partię do innej zakładki" (znalazł architekt przy walidacji, nie recenzent) + 2 znaleziska Sparka; (2) moc rozróżniająca T1/T2 (P3 Sparka). Przesłanki briefów potwierdzone, zero regresji istniejących testów; zgłosił blokadę profilu Playwright MCP zamiast obchodzić.
- Spark jako recenzent: r1 — 1 realny defekt zawyżony do P1 (wąskie okno → P2), 1 realny P2, **przeoczył D1**; r2 — 2 trafne P3 testowe, 1 P2 o znikomej osiągalności (zostawione). Raporty kompletne przy briefie ~5 KB z diffem podanym ścieżką.

**Etap 3 — Bug #2349 (mignięcie motywu), 2026-09-26, 1 fala + tor dokumentacji:**
- Spark (FE: skrypt startowy, `ThemeMode`, ikona CSS-em, mixin, wpis w AGENTS.md; 1 brief): **1 runda korekty — z winy planu** (luka architekta: trasy `RenderMode.Client` bez stylów PrimeNG → białe płótno; wykryte walidacją Playwright, nie recenzją). Obalił 1 przesłankę (4. konsument przycisku, `logged-topbar`). Recenzja Gemini: **0 defektów w diffie** — jej jedyne P1 to zachowanie sprzed poprawki (zapis preferencji systemu), P2 bez efektu (flex blokifikuje ikonę), P3 przyjęte w planie. Audyt SCSS Sparka: komplet, bez pominiętego pliku (2. przebieg próby).
- Gemini (dokumentacja WP/DEC/UI, 1 brief `-Access write`): **1 runda korekty** po recenzji Sparka — realne: fałszywy cytat przypisany WP-WYBOR-JEZYKA, 2 zaległe zdania w decyzji, brak datowanej rewizji; Gemini sam zgłosił ryzyko formy (przepisanie „Konsekwencji”). Po korekcie bez drugiej rundy.
- Sonnet `tester` (2 czerwone speci): **2 rundy** — (1) goły `localStorage` pod Node 26 (pułapka środowiska) + pierwszy raport zablokowany na kolizji runnera zamiast powtórzenia; (2) komentarze w czasie teraźniejszym (z briefu architekta, speci zostają na stałe). Obalił przesłankę o teście serwerowym (`afterNextRender` nie słucha `PLATFORM_ID`).
- Spark jako recenzent dokumentacji: 4×P1 zgłoszone, w tym 1 fałszywe (ikona/logotyp „bez decyzji” — kryterium akceptacji Buga), reszta realna, ale zawyżona (P2/P3).

**Ocena po 3 etapach (2026-09-26):** Gemini — 3 briefy, 1 runda korekty; Spark — 2 briefy, 2 rundy (1 z winy planu); Sonnet — 3 briefy wykonawcze + 1 dokumentacja + 1 testowy, 7 rund. Gemini **nie** wymaga więcej poprawek niż Spark i Sonnet → zostaje wykonawcą (zgodnie z decyzją użytkownika z 2026-09-25); wpisane do reguły 14 globalnego CLAUDE.md. Recenzenci Spark i Gemini nadal zawyżają priorytety — obalanie P0/P1 jednym poleceniem zostaje obowiązkowe.

**Po ocenie — Feature 1755 etap 5, PBI #1760 (usunięcie konta), 2026-09-28** (wysoka stawka, obie linie `wykonawca-opus`):
- Opus BE: 5 rund po raporcie (1 z winy planu — kontrakt kasowania w DbDiagram pomijał 3 FK; reszta z recenzji Sparka, Astry i drugiej recenzji Sparka). Każdą rundę dowodził mutacjami. Obalił 3 przesłanki architekta i 1 twierdzenie recenzenta (NULL w indeksie filtrowanym koliduje — błąd 2601).
- Opus FE: 5 rund (rozstrzygnięcia jego pytań, recenzja Sparka, P1 Astry, **wykrycie klasy defektu w `authInterceptor` → Bug #2498**, normalizacja porównań).
- Spark recenzent: FE 3×P2 (2 obalone: zachowanie globalne sprzed diffu, kont bez hasła nie ma), BE 1×P2 realny + 1 P3 FAŁSZYWY (NULL w indeksie); recenzja poprawek „poprawny” z 1 P2 (luka bramy SQL bez bazy). **Przeoczył P1 Astry** (ponowienie po 401 w imieniu innego konta) — Astra pozostaje bramką nie do zastąpienia przy wysokiej stawce.
- Test prawdziwego usunięcia w przeglądarce na lokalnej bazie z kopią `BACKUP … COPY_ONLY` (katalog instancji, nie %TEMP% — usługa SQL nie ma tam praw) i `RESTORE WITH REPLACE` — wzorzec do powtórzenia przy operacjach nieodwracalnych.

**Feature 1755 etap 6, PBI #1761 (zakładka „Program”), 2026-09-28** (zwykła stawka; Gemini BE, Spark FE logika, Sonnet FE ekrany):
- Gemini BE: 1 runda po recenzji Sparka (2×P1 zgłoszone, 1 obalone jako P1; 4×P2). Gemini korekta A2: 0 rund. Korekta A (Gemini) urwana przez 429 — dokończył Spark bez uwag (to limit, nie runda korekty). Przeglądarka Gemini 2×2: raport przeoczył 2 odchylenia, które znalazł architekt na zrzutach; koszt 2,43 M wejścia + 23 M z cache (Playwright).
- Spark FE (brief B, logika + strażniki): 3 rundy — (1) 3 czerwone speci poza zakresem jego `--include`, (2) P2 z recenzji Gemini (409 READ_ONLY), (3) brakujący test wyścigu (P3 Gemini). Korekty B/C/D/E po przeglądarce: B — 1 runda z winy planu (6rem obcina godzinę), C/D/E — 0. Spark raz uruchomił `git status` wbrew zakazowi (tylko odczyt). Uwaga Sparka: brief w %TEMP% jest poza jego workspace — sklejać treść.
- Sonnet FE (brief A, ekrany wg Figmy): przekazanie przy 302 tys. (strażnik kontekstu) → kontynuacja świeżym agentem bez regresji; 1 punkt briefu odwołany z winy planu (makieta rysowała koło wbrew dokumentowi).
- Recenzenci: Spark (diff Sonneta + audyt SCSS) poprawny 0,85, 1 P2 realny, reszta P3; Gemini (diffy Sparka) poprawny 0,95–0,98, trafne P3 testowe, 1 zawyżone P1 (→ P2).

**Feature 1755 etap 7, PBI #1762 (zasady programu), 2026-09-28…29** (wysoka stawka; pierwszy etap na routingu z 2026-09-28: Opus = pliki z niezmiennikiem, Sonnet = ekrany, Spark/Gemini = tekst):
- Opus BE (BE-1, BE-2, BE-3a): 1 runda korekty (BE-3a-1), reszta 0. **Strażnik kontekstu: 5 przekazań** (BE-1, BE-2, BE-3a-2, BE-3b przy zerze zmian, korekta po Astrze przy 305 tys.). Kontynuacje świeżym agentem, w tym korekta po Astrze w dwóch kolejnych częściach: 0 rund korekty, bez regresji.
- Opus FE-L2a/L2b (logika sekcji): 0 rund.
- Spark:
  - F0: 1 runda.
  - FE-E1b i BE-3b A/B/C: 0 rund. BE-3b przejął od Opusa na CZERWONYM i uruchomił `dotnet` przez interop bez problemu.
  - E2b: +1 runda z recenzji (P2).
  - Korekty po przeglądarce i po Astrze: 0 rund.
  - Dokumentacja: 1 runda z recenzji. Wersja v1 słusznie zatrzymana na 2 błędnych przesłankach briefu.
- Gemini: 2 briefy (FE-L1a, BE sekcja 0), po 1 rundzie. Jako recenzent: kod bez fałszywych P0/P1; dokumentacja — 1 fałszywe P0 i 3 P1 zawyżone. **Limit 2026-09-28 23:25** (429, reset po 39 h). Recenzje kodu Sparka przeszły na Sola `high`, dokumentacja na Sparka.
- Sonnet:
  - FE-E1: 2 przekazania — `get_metadata` Figmy zjadło 305 tys. bez kodu, potem i18n. Po nich E1a: 0 rund.
  - E2a: 0 rund z walidacji, 1 z recenzji (P3).
- Recenzenci etapów:
  - Sol (zastępstwo): 3 przebiegi, 0 fałszywych P0/P1.
  - Spark: fałszywe P0 („`Rollback()` po 1205 maskuje błąd”) obalone eksperymentem z prawdziwym zakleszczeniem.
  - **Astra po wszystkich recenzjach etapów znalazła jeszcze 2×P1 + 4×P2** (m.in. próg czytany przed blokadą udziału, drabina poziomów vs zapisany poziom) — trzeci raz bramka nie do zastąpienia przy wysokiej stawce. Jej pierwszy przebieg urwał limit Codexa (817 s); ponowiony po resecie.
- Przeglądarka (Spark): 3 defekty (fokus na BODY po Anuluj/Escape, koszt awansu wpisany wprost nie ożywia „Zapisz”, wiersz poziomu na 360 px) → korekta: 0 rund.
- **Błędne przesłanki architekta: 5**:
  - brief Astry twierdził, że jest ponowienie po 1205 i blokada edytorów w zapisie;
  - cd2: „identyfikacja zwraca najniższy poziom” przy pauzie przed odczytem udziału;
  - cd1: „dokładnie 21 czerwonych” — było 22 z BillingApiTests;
  - brief Figmy zakładał ramki EN maili;
  - recenzja BE niekonsekwentnie wyłączała widoki bez zapisu.

  Wszystkie wyłapali wykonawcy albo recenzenci.

**Feature 1755 etap 8 — Bugi #2556, #2557, #2558, #2574, #2581 (poprawki po testach), 2026-09-29** (zwykła stawka, test-first, tydzień Claude'a ŻÓŁTY; commit `ca259b2`):
- Gemini: T1 i T4 padły na 429 przed pierwszą zmianą → wszystkie testy (T1–T6b) na Sparku, łatki poza nim (test i łatka na różnych liniach): F1/F3/F4 Sonnet, F2/F5 `mechanik`.
- Spark (testy): T1 — 1 runda z winy planu (`sonarjs/max-lines` → osobny `settings-program-reloads.spec.ts`); T3 — architekt poprawił 1 strażnika, który utrwalał bug (`[false,true]` → `[false,false]`); T5 i T6b — rundy z recenzji Sola; T2, T4, T6 — 0.
- Sonnet F1/F3/F4: 0 rund po walidacji fali 2; F3 obalił przesłankę briefu (synchroniczne cofnięcie przełącznika nie działa — `afterNextRender`).
- `mechanik` F2: 0; F5: zgłosił 2 timeouty jako skutek łatki — przyczyna w teście (`whenStable()` przy wiszącym żądaniu), poprawił architekt.
- Przeglądarka (Spark 2×2): bez odchyleń; poza zasięgiem kreator, zablokowana drabina i #2558 (brak danych na koncie demo).
- Recenzenci: Sol (testy Sparka, zastępstwo Gemini) 2 przebiegi, 5×P2 realnych, 0 fałszywych P0/P1. Spark (kod) przebieg 1: poprawny 0,85, 1 P3 realny; przebieg 2: „niepoprawny” z P1 obalonym jako P1 — utrata sesji w trakcie pracy to zachowanie globalne sprzed diffu (tak samo Konto/Program) → osobny Bug.
- **Błędne przesłanki architekta: 2** — przyczyna #2581 „tylko `AccountPrograms.list()`” (pomiar SSR po łatce znalazł listę partii i sprzedawców → druga runda test-first); synchroniczne cofnięcie przełącznika w F3.

**Feature 1755 etap 9 — Bugi #2587 (sesja, wysoka stawka), #2588, #2589, #2590, 2026-09-29** (test-first; merge `e82c9a6`; follow-upy Bug #2605, #2606):
- Gemini: F3 padł na 429 → F3 na Sparku; recenzje kodu Sparka i test casów przejął Sol `high`.
- `wykonawca-opus` (#2587): 0 rund z walidacji fal; 2 rundy z bramki Astry (2×P1: wynik przestarzałego odświeżenia zmieniał bieżącą sesję → generacja sesji; spóźniony `Set-Cookie` → przerwanie żądania na końcu generacji).
- Spark (kod): F2, F3, F4 — 1 korekta komentarza (F3). Spark (testy): T1 z lukami (korekta), T4 w dwóch podejściach, T5 — 1 test poprawił architekt (`match()` zdjął R′ z listy otwartych), T6/T7/T8 — 0. Nazwy helperów po polsku → przemianowane na wzór `itXxxSpecs`.
- QA Sphere: Spark 14 przypadków + 3 rundy korekty z recenzji Sola.
- Przeglądarka (Spark V1–V3): wszystkie 4 Bugi potwierdzone lokalnie.
- Recenzenci: Spark R1/R5/R6 — P2 z R5 obalone dowodem (scenariusz wymaga żądania gościa); Sol R3 i recenzja QA bez fałszywych P0/P1.
- **Astra przebieg 3 zablokował limit Codexa (do 2026-10-03 19:10)** → na decyzję właściciela Opus 5.5 `xhigh` jako recenzent tylko do odczytu („gotowe do scalenia”, 0,85). Astrę można powtórzyć po resecie.
- **Błędne przesłanki architekta: 2** — T6: „`TestRequest.cancelled` po `flush` jest false” (jest true — Spark asertował przed flush); F6: „mutacja samego filtra da czerwony test” (maskuje ją `mergeMap` → dołożono T8 przypinający flagę).
- Zużycie (token-report): Claude 113,6 mln (Opus architekt 73,6 · `wykonawca-opus` 28,7 · tester 11,1), Spark 85,8 mln / 824 wywołania, Codex 7,6 mln.

**PBI #2460 — refaktor fokusu formularzy (Signal Forms) i nazw wejść `FieldTree`, 2026-09-29/30** (zwykła stawka, testy charakteryzujące przed refaktorem; merge `5deae6d`, krok 7 → PBI #2615):
- Gemini: 429 na starcie fali 1 → B2 na Sparku; cała implementacja (B1–B4, C1–C3) na Sparku. Codex z limitem do 10-03 → recenzja krzyżowa na decyzję właściciela: Sonnet `wykonawca` tylko do odczytu.
- Spark: B4 — 1 STOP słuszny (inline `template:` w specu zakazany → hosty w plikach); B3 — stare JSDoc poprawione przez samego Sparka; C1 — 3 mikroodchylenia zaakceptowane po diffie; B1, B2, C2, C3 — 0 rund.
- Recenzent Sonnet: „poprawny” 0,85, 0 P0/P1/P2; 4×P3 — 1 realny (stary komentarz `field`, poprawił architekt), 2 obalone (nazwa `currentProgramField` i `filledFromRegistry` były w specyfikacji PBI — brief recenzenta ich nie wymienił), 1 informacyjny.
- **Błędne przesłanki architekta: 3** — podgląd i helpery „nie w git” (były w 922f1d2); budżet `AGENTS.md` 61 727 B (był 63 883 B → krok 7 nie wszedł); kryterium „brak `()()` w zmienionych plikach” za szerokie.

**PBI #2617 — nazwy wejść edytora godzin (`hours`, `day`) + 3 przypadki QA Sphere, 2026-09-30** (niska stawka; merge `8852003`; QA: folder 114, nowe 1180–1182, aktualizacja wymagań 1071–1074, 1080, 1082):
- Gemini: limit tygodniowy do 14:12 → oba briefy (K1 refaktor, Q1 przypadki QA) na Sparku. Sol: limit do 10-03 → recenzja krzyżowa obu na Sonnecie `wykonawca` tylko do odczytu (jak #2460).
- Spark: K1 — 0 rund (3 testy charakteryzujące zielone na starym kodzie, potwierdzone u architekta przez stash); Q1 — 1 runda korekty (2×P1 + 1×P2).
- Recenzent Sonnet: K1 — 1×P3 realny (nazwa testu, poprawił architekt jedną linią); Q1 — 2×P1 potwierdzone w `program-info.ts:264-270` (G2/G3 zakładały aktywny `Zapisz` przy wartości równej zapisanej), 1×P2 realny (G1 nie dowodził wyczyszczenia godzin → krok z zakresem zastępczym). 0 fałszywych P0/P1.
- **Luka briefu architekta: 1** — brief Q1 nie podał, że `Zapisz` jest nieaktywny, gdy wartość = stan zapisany (`pendingChanges` porównuje wartości); oba P1 z niej. Brief przypadków QA dla formularza z porównaniem wartości musi to mówić wprost.

**Bug #2605 (sesja konta, Web Locks) + Bug #2606 (programy konta w Biznesie), 2026-09-30** (wysoka stawka; merge FE `c741504`, Dokumentacja `11c651d`; QA: foldery 125/126, nowe 1183–1193, aktualizacje 1166–1168, 1176–1179):
- Gemini: limit na starcie fali 1 → T-C (testy #2606) i D2 (dokumentacja) na Sparku; Gemini wróciło jako recenzent (R2, RQ1). Codex z limitem do 10-03 → bramka końcowa: **Opus 5.5 zamiast Astry** (decyzja właściciela), wynik „gotowe” 0,8, tylko P3.
- `wykonawca-opus`: P-A, P-B — 0 rund z walidacji fali; K-G1 po bramce (połykanie tylko własnego `AbortError`, 4 testy, dowiedzione mutacją) — 1 runda.
- Spark: T-A/T-C — 1 runda korekty testów (K-TA, K-TC po R2); D2 — 1 zdanie o filtrach (K-D2); D1 — 1 runda po bramce (K-G2, uzasadnienie decyzji 4); P-C — 0 rund; **Q1 — 3 rundy** (K-Q1, K-Q1b, K-Q1c) po recenzji Gemini RQ1, w tym usunięcie przypadku nieobserwowalnego na seedach.
- Recenzenci: Spark R1 (P-A+P-B) „poprawny” 0,8; Gemini R2 (testy + P-C + dokumentacja) łatka 0,98 / testy 0,95 → K-TC; Spark R-KG1 „poprawny” 0,85, 1×P2 obalony (it.each w `refresh-cookie-lock.spec` już pokrywał rejestrację).
- **Błędne przesłanki architekta: 4** — P7 (Sprzedawcy po zmianie konta) nieobserwowalny na seedach; próg bezczynności 16 min (jest 21: JWT 15 + ClockSkew 5 + zapas); uzasadnienie „osierocone ciasteczko” (właściwe: spóźniony `Set-Cookie` nadpisuje ciasteczko nowej sesji); „nowa karta pokazuje stronę bez sesji” (czeka w inicjalizatorze — poprawił Spark K-G2).
- Poza zakresem → Bug #2623 (BE: wyścig rotacji refresh tokenu); StaffSession — bez defektu.
- Tokeny: Claude 114,4 M (architekt 71,1 M, `wykonawca-opus` 42,7 M, `mechanik` 0,65 M), Spark 135,3 M / 1 077 wywołań, Gemini 17,8 M (2 przebiegi `failed`), Codex 0.

**Why:** reguła wymaga porównania per silnik-autor po 3 etapach; bez zapisu dane giną między sesjami.
**How to apply:** po każdym kolejnym etapie dopisz blok w tym samym kształcie; po trzecim — porównaj Gemini vs Spark (rundy korekty, P0/P1 z recenzji) i wpisz wynik do reguły 14. Powiązane: [[disabled-przycisk-oddaje-fokus-do-body]], [[logo-w-qr-budzet-w-slowach-kodowych]].
