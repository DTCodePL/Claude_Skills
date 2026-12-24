# Protokoły prób routingu

Plik normatywny razem z globalnym `CLAUDE.md` (źródło: `D:\projects\DTCode\Claude_Skills\harness\CLAUDE.md`). Warunki ogólne prób są w regule 14 („Próby”) tamtego pliku, a spis prób z jednym zdaniem na próbę w `routing-szczegoly.md` § Reguła 14; tutaj leżą protokoły: warunki, kryteria i rozstrzygnięcie. Czytasz go, gdy planujesz funkcję wysokiej stawki, przydzielasz brief do ramienia próby albo ją rozliczasz.

Opisy przeniesiono dosłownie 2026-12-20 (zmieniono tylko wcięcie listy): próby w toku z reguły 14 globalnego `CLAUDE.md`, próby zamknięte z reguły 14 w kolejnych wersjach pliku. Odczyty AA, przebiegi prób i dawne wersje reguły: archiwum `D:\projects\DTCode\Claude_Skills\docs\routing-historia.md`.

## Próby w toku

- **C2 (od 2026-11-01):** `wykonawca-sonnet-xhigh` wobec `wykonawca-opus`, po 3 briefy naprzemiennie w kolejnych funkcjach wysokiej stawki, ta sama para recenzenta (Wonder Full `max` albo Sol `high`), bramka bez zmian. Kryterium (właściciel, 2026-11-01): Sonnet przejmuje linię, jeśli spełni wszystkie trzy warunki:
  - potwierdzone P0/P1 ≤ Opus;
  - rundy korekt ≤ Opus;
  - koszt na brief ≤ 0,75× Opusa.

  Inaczej zostaje Opus, który do rozstrzygnięcia pisze pliki niezmiennika poza ramieniem próby.

  **Od nowa na modelach 5.6 (właściciel, 2026-12-21).** Oba ramiona przeszły na 5.6: `wykonawca-sonnet-xhigh` na `claude-sonnet-5-6`, `wykonawca-opus` na `claude-opus-5-6`. Próba liczy się od nowa: 3:3 na parze 5.6, te same trzy kryteria i ta sama para recenzenta. Zebrane wcześniej 3:3 na Sonnecie i Opusie 5.5 nie zostało rozliczone; zostaje w rejestrze jako historia i nie wchodzi do rozstrzygnięcia. Kontekst AA z 2026-12-21 (pewność niska): Sonnet 5.6 `xhigh` 57 przy 2,80 $ za zadanie, Opus 5.6 `xhigh` 62 przy 3,35 $, czyli 0,84×; kryterium kosztu rozstrzyga koszt briefów w rejestrze, w którym przeważa odczyt cache, u Sonneta za połowę stawki Opusa.
- **D (od 2026-11-01):** `koordynator-fali`, 3 fale w kolejnych PBI. Kryterium (właściciel, 2026-11-01): rundy i potwierdzone defekty nie wyższe niż linia bazowa archetypu **i** koszt Claude'a na falę niższy o ≥ 30 %. Inaczej agent idzie do `~/.claude/agents-archiwum/`. Od 2026-12-21 `koordynator-fali` biegnie na `claude-sonnet-5-6`; fale liczą się dalej, a rejestr podaje model każdej fali.
- **E3 (od 2026-11-01):** agenci poza `koordynator-fali` mają `omitClaudeMd: true`, a piszący albo audytujący kod czytają najpierw `AGENTS.md` repo. A/B na 3–4 briefach; gorsze rundy albo defekty niż linia bazowa oznaczają wycofanie.
- **G4 (od 2026-11-24):** Gemini 4 Neon `xhigh` (`-Access read`) recenzuje pliki niezmiennika naprzemiennie z Wonder Full `max`, po 3 recenzje w kolejnych funkcjach wysokiej stawki. Pliki pisze dalej `wykonawca-opus`, bramka według reguły 6. Kryterium (właściciel, 2026-11-24): Neon staje się równorzędnym recenzentem tych plików, jeśli spełni wszystkie trzy warunki:
  - potwierdzone P0/P1 ≥ Wonder;
  - obalone P0/P1 ≤ Wonder;
  - bramka nie znajduje w plikach po Neonie więcej potwierdzonych defektów niż po Wonderze.

  Inaczej zostaje Wonder Full `max`.
- **CA (od 2026-11-24):** `claude-sonnet-5-5-high` przez `agy` (pula Google „Claude and GPT”, `-Access write`) — 3–4 briefy bez niezmiennika i bez Figmy, recenzja spoza rodziny Claude (to rodzina Claude: nie recenzuje pracy Claude'a ani odwrotnie). Kryterium (właściciel, 2026-11-24): rundy korekt i potwierdzone defekty nie wyższe niż linia bazowa archetypu (Spark `max` / `wykonawca` Sonnet) i żaden 429 Gemini z powodu próby. Wtedy linia jest dopuszczona, gdy tempo tygodnia Claude'a przekracza +10 pp; inaczej zostaje poza routingiem. Stan 2026-12-21: `agy models` (1.5.16) ma tylko Claude Opus i Sonnet 5.5, więc próba biegnie dalej na `claude-sonnet-5-5-high`; Sonnet 5.6 w `agy` to nowa para do potwierdzenia przed pierwszym briefem.
- **S1 (od 2026-12-22, właściciel):** klauzula stopu z progiem (globalny `CLAUDE.md`, „Kontrakt briefu”) i `reguly/kontrakt-wykonawcy.md` w stylu ASD-STE100, razem, więc próba nie rozdziela ich skutków. Obejmuje 30 kolejnych briefów we wszystkich projektach, w tym co najmniej 10 dla Codexa i 10 recenzji albo audytów. Wpis briefu w rejestrze dostaje znacznik `S1` i podaje: zatrzymanie (słuszne albo zbędne), poprawione drobne nieścisłości i rundy korekt. Zmiany zostają, jeśli spełnią wszystkie warunki:
  - żaden wykonawca nie poszedł dalej mimo błędnego założenia, które zmieniło wynik;
  - najwyżej 1 przebieg skończył się bez wyniku przez drobną nieścisłość albo zatrzymaną recenzję;
  - rund korekt nie ma więcej niż w linii bazowej archetypu.

  Złamanie pierwszego warunku od razu przywraca dawną klauzulę wykonawcy; złamanie innego wraca do właściciela. Brief ZEB-2783 T2, w którym wykonawca nie zauważył błędnego założenia architekta, nie kończy próby (właściciel, 2026-12-22). Trzydzieści briefów wykryje szkodę, ale nie dowiedzie poprawy jakości. Pomiar przed próbą: archiwum, sekcja z 2026-12-22. W C2 oba ramiona pracują od początku na nowym kontrakcie.
- **EM (od 2026-12-24):** Muse Ember 1.1 `max` (`muse-ember-1.1-contributor`) wobec Sparka 1.3 `max` (`muse-spark-1.3-contributor`) jako wykonawca, `-Access write`, po 5 briefów naprzemiennie.
  - **Zakres:** implementacja bez niezmiennika i bez Figmy oraz testy według wzorca, czyli briefy, które po zwykłej kwalifikacji i tak dostałby Spark `max`. Poza próbą zostają u Sparka: recenzje, audyty, dokumentacja, QA Sphere i briefy operacyjne.
  - **Przydział:** o ramieniu decyduje kolejność, nie trudność. Briefy łączysz w 5 par tego samego archetypu: implementacja FE, implementacja BE albo testy, każdy co najmniej raz. Pierwszy brief pary dostaje Ember, drugi Spark. Ramię zapisujesz w planie przed startem.
  - **Równe warunki:** ten sam szablon briefu, a korekta wraca do tego samego ramienia. Oba ramiona recenzuje ta sama para spoza Muse, a brief recenzji nie podaje modelu autora. Przebieg przerwany przez limit albo awarię serwera powtarzasz w tym samym ramieniu i nie liczysz go.
  - **Zapis:** wpis w rejestrze dostaje znacznik `EM` i osobno dla każdego briefu podaje: ramię, archetyp, pierwsze przejście, rundy korekt z winy wykonawcy i osobno z winy briefu, potwierdzone i obalone P0–P2, defekty po odbiorze, czas przebiegu oraz stosunek kosztu do Sparka i commit. Briefy i raporty recenzji obu ramion trzymasz do oceny w `D:\projects\DTCode\_robocze\EM\` z plikiem `.zachowaj`, żeby nie usunęło ich sprzątanie po 14 dniach. Brief może liczyć się także do S1, bo oba ramiona mają ten sam kontrakt.
  - **Koszt:** tokeny z `token-report.py` razy cennik za 1M (cache / wejście / wyjście): Ember 0,002 / 0,07 / 0,35 $, Spark contributor 0,002 / 0,10 / 0,20 $. Zniżka contributor dla Embera jest niepotwierdzona, więc liczysz go po cenie standardowej.
  - **Ocena (właściciel, 2026-12-24):** po 5 parach Opus 5.6 `xhigh` w świeżej sesji architekta czyta wpisy `EM`, briefy, diffy i recenzje obu ramion. Ocenia, który model lepiej nadaje się do naszych zastosowań: poprawność, trzymanie się specyfikacji, czytelność kodu, rundy, czas i koszt, osobno dla FE, BE i testów. Wynikiem jest rekomendacja z pewnością: Ember, Spark albo kombinacja, np. podział według archetypu lub złożoności albo Ember pisze kod, a Spark testy. Ember i Spark to jedna rodzina, więc kombinacja nie może oznaczać, że jeden recenzuje drugiego. Decyduje właściciel.

  Kryterium (właściciel, 2026-12-24): Ember zastępuje Sparka `max` w całym zakresie próby, jeśli spełni wszystkie warunki:
  - rundy korekt z winy wykonawcy ≤ Spark;
  - potwierdzone P0/P1 z recenzji i defekty po odbiorze ≤ Spark;
  - koszt na brief ≤ 1,25× Sparka;
  - przy remisie w dwóch pierwszych warunkach krótsza mediana czasu przebiegu.

  Gdy spełnia je tylko w części archetypów, ocena rozważa kombinację; gdy w żadnym, zostaje Spark `max`. Potwierdzone P0 Embera albo dwa jego przebiegi bez użytecznego wyniku wstrzymują próbę i sprawa wraca do właściciela. Pięć par wykryje wyraźną różnicę, nie małą, więc pewność rozstrzygnięcia jest niska. Sonda z 2026-12-24 sprawdziła tylko odpowiedź tekstową; zapis i narzędzia potwierdza pierwszy brief. Dane sprzed próby: archiwum, sekcja z 2026-12-24.

## Próby zamknięte

**Próba A6 — od 2026-12-19, zamknięta 2026-12-22, bramką jest `gpt-6.3-astra` `high`.** `gpt-6.3-astra` `high` (`-Mode review`, odczyt) jako kandydat na bramkę. W najbliższej funkcji wysokiej stawki czyta ten sam diff co bramka Sol `max`, po niej i przed poprawkami jej znalezisk; FE i BE osobno, sekwencyjnie. Bramką pozostaje Sol `max`. Przed i po każdym przebiegu zapisujesz z `[pule]` procent okna 5 h i tygodnia Codexa. Kryterium (propozycja architekta, właściciel potwierdza przed pierwszym przebiegiem): Astra zastępuje Sola `max`, jeśli spełni wszystkie warunki:
- potwierdzone P0/P1 ≥ Sol `max`;
- obalone P0/P1 ≤ Sol `max`;
- jeden przebieg (FE albo BE) zużywa ≤ 50 % okna 5 h, a funkcja ≤ 2× tygodnia, który zużywa Sol `max`.

Po jednej funkcji wynik idzie do właściciela: zmiana bramki, przedłużenie próby albo powrót do samego Sola.

**Pierwsza funkcja — Bug ZEB #3826 (2026-12-21), sam BE, bez prawdziwego defektu w diffie.** Sol `max`: 0 P0/P1, 2 P2 (1 potwierdzona, 1 obalona), 519 s. Astra `high`: 0 P0/P1, 1 P2 (ta sama, potwierdzona), 128 s. Zużycie Codexa: Sol ok. 16 pp okna 5 h i 3 pp tygodnia, Astra ok. 6 i 1. Funkcja nie rozróżnia jakości, bo żaden recenzent nie miał P0/P1 do znalezienia. **Decyzja właściciela (2026-12-21): próba przedłużona.** Bramką zostaje Sol `max`. Astra `high` czyta ten sam diff w kolejnej funkcji wysokiej stawki, najlepiej z FE i BE.

**Druga funkcja — PBI ZEB #3623 (2026-12-21), FE i BE, z prawdziwymi defektami w diffie BE.** FE: Sol `max` 0 P0/P1, 1 P2 (obalona jako poza zakresem), 4 P3, 8,9 min, ok. 9 pp okna 5 h i 2 pp tygodnia; Astra `high` 0 P0/P1, 0 P2, 1 P3 (ta sama co jedna z Sola, potwierdzona), 1,7 min, ok. 5 pp okna i 1 pp tygodnia (plus 6 pp przebiegu przerwanego przez architekta). BE, cały diff: Sol `max` 2 P1 potwierdzone, 1 P2 poza zakresem, 2 P3 obalone, 11,7 min (plus przebieg STOP 2,7 min z powodu sprzeczności w dokumentacji), ok. 16 + 5 pp okna i 3 pp tygodnia; Astra `high` znalazła oba defekty, ale jeden oceniła jako P2 (1 P1 i 1 P2 potwierdzone), 1 P2 obalona, 2 P3 (1 potwierdzona), 3,5 min, ok. 12 pp okna i 1 pp tygodnia. BE, delta poprawek: Sol `max` potwierdził naprawę obu P1, zgłosił 1 nowe P1 (obalone: stan niemożliwy, duplikat PaymentIntentu) i 3 P3 (potwierdzone), 8,4 min; Astra `high` „zatwierdzić”, ten sam przypadek jako P2 (sama wskazała brak drogi produkcyjnej; obalona), 1 P3 (= Sol), 2,6 min; oba przebiegi razem 10 pp okna i 2 pp tygodnia. Kryteria: potwierdzone P0/P1 — Astra 1 wobec Sola 2 (drugi defekt Astra znalazła, ale jako P2) — warunek niespełniony ściśle; obalone P0/P1 — Astra 0 wobec Sola 1 — spełniony; koszt — spełniony (przebieg ≤ 12 pp okna, funkcja ok. 3 pp wobec ok. 7 pp tygodnia Sola). Czas: Astra 3–5× szybsza. **Decyzja właściciela (2026-12-21, brama PBI #3623): próba przedłużona.** Bramką zostaje Sol `max`; Astra `high` czyta ten sam diff w kolejnej funkcji wysokiej stawki.

**Trzecia funkcja — PBI ZEB #3980 i #3981 (2026-12-22), FE i BE, Astra bez Sola** (właściciel, 2026-12-21: „sol nie ma sensu, astra jest lepsza i tansza teraz”). Trzy rundy: 4 P1 zgłoszone, 3 potwierdzone, 1 zawężone; runda 3 bez P0/P1. Pierwsza runda: BE 303 s, FE 421 s. Wszystkie rundy razem: ok. 58 pp okna 5 h i 9 pp tygodnia. **Decyzja właściciela (2026-12-22): Astra `high` zastępuje Sola `max` na stałe.** Kryterium potwierdzonych P0/P1 nie zostało wcześniej spełnione ściśle (funkcja druga: 1 wobec 2, drugi defekt oceniony jako P2), więc P2 Astry w plikach niezmiennika sprawdza się jak P1.

Reguła 14 do 2026-12-20:

> Próby Figma i tester są zamknięte (archiwum); przy `tester` dalej obserwujesz brief Buga („fałszywy czerwony”), fałszywą zieleń i przebiegi > 300 tys.

Reguła 14 przed dietą z 2026-12-20:

- **Zamknięte** (rejestr i archiwum):
  - Figma — zostaje `wykonawca` Sonnet `high`;
  - tester — Haiku 5.5 `xhigh`; dalej obserwujesz brief Buga („fałszywy czerwony”), fałszywą zieleń i przebiegi > 300 tys.

Protokoły z rozstrzygnięciem — reguła 14 z 2026-11-01 (archiwum, część 1):

**Próba A/B linii Figmy — zamknięta 2026-10-12, zostaje Sonnet.**
`wykonawca` (Sonnet 5.5 `high`) wobec Opusa 5.5 `medium`, po 3 briefy
(PBI #1603/#2369, stały recenzent Spark `xhigh`): Sonnet 4,71 $/brief,
1,67 rundy, 4,0 defektu; Opus `medium` 6,42 $/brief (1,36× > progu
1,3×), 1,0 rundy, 2,67 defektu. Decyzja właściciela wg kryterium
ustalonego przed próbą; agent `wykonawca-opus-medium` przeniesiony do
`~/.claude/agents-archiwum/`. Dane: rejestr (wpisy 1603-FE-2…K-1)
i pamięć `proba-ab-linii-figmy`.

**Próba testera na Haiku 5.5 — zamknięta 2026-10-13, Haiku przejmuje
linię `tester`.** `tester` (Sonnet 5.5 `medium`) wobec `tester-haiku`
(Haiku 5.5 `xhigh`), po 3 briefy (PBI #2705, #2715, #2473; stały
recenzent Spark `max`): Sonnet 4,08 $/brief, 1,33 rundy, 10,3 realnego
defektu; Haiku 2,44 $/brief (0,60× ≤ progu 0,75×), 1,00 rundy, 10,3
defektu. Kryterium ustalone przed próbą spełnione; od 2026-10-13
`tester` biegnie na Haiku 5.5 `xhigh`, stary agent (Sonnet) i agent
próby `tester-haiku` przeniesione do `~/.claude/agents-archiwum/`.
Zastrzeżenia do obserwacji w kolejnych briefach: w próbie nie było
briefu Buga (warunek „fałszywy czerwony” niesprawdzony), Haiku miał
3 P1 fałszywej zieleni wobec 2 u Sonneta (wszystkie w jednym briefie),
a 2 z 3 jego briefów przekroczyły 300 tys. kontekstu i szły
z kontynuacją (koszt wliczony). Dane: rejestr (wpisy 2705-BT-1/2,
2715-T1a/b, 2473-T-1) i pamięć `proba-testera-haiku`.
