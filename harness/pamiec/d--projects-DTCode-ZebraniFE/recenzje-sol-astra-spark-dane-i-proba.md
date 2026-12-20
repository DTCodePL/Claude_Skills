---
name: recenzje-sol-astra-spark-dane-i-proba
description: "Recenzje Codexa w liczbach (Sol 5.6 high vs Astra max, 2026-09-21…23) i próba Sparka jako recenzenta kodu Sonneta od 2026-09-23 — kryteria i miejsce na wyniki"
metadata:
  node_type: memory
  type: project
  originSessionId: f5a4ad11-8739-4369-8fdb-9e0bc621745b
  modified: 2026-09-23T20:24:50.871Z
---

Dane z rolloutów Codexa (wątki-dzieci `codex exec review`) i `rate_limits`:

| Recenzja | Koszt (szac.) | Okno 5 h | Tydzień |
| --- | --- | --- | --- |
| Sol 5.6 `high`, 6 recenzji | 0,6–3,5 $ | +3…+23 pkt | ~+3 % |
| Astra `max`, cały PBI #2137 | ~7 $ | 25 → 91 % (+66) | 39 → 49 % |
| Astra `max`, CR #2263 BE (mały diff) | ~2,8 $ | wspólnie z 2 Solami: 3 → 59 % | — |

Koszt recenzji to w ~80 % **wejście** (czytanie kodu, 95 % z cache), reasoning
~9 % — effort nie jest dźwignią kosztu, wybór diffów jest. Jakość: CR #2263 BE
(ten sam diff, równolegle) — 2 z 3 znalezisk wspólne, tylko Astra: wyścig przy
limicie prób, tylko Sol: złamanie reguły hoistingu (throttling w Auth). PBI
#2137: Astra po dwóch recenzjach Sola i poprawkach znalazła 5 realnych P2
(podwójny POST, pominięte odświeżenie kart, `retryAfterSeconds: 1e20`,
zawieszone żądanie po błędzie ładowania, brak sprawdzenia roli klienta).

**Decyzja 2026-09-23 (Damian zatwierdził):** Astra `max` jako bramka końcowa raz
na feature wysokiej stawki; Fable nie recenzuje; recenzent zawsze z innej
rodziny niż autor (reguła 13 globalnego `CLAUDE.md`).

**Próba (od 2026-09-23):** przez 3 etapy Sol recenzuje cały diff, a równolegle
Spark `xhigh` — pliki Sonneta, Gemini `gemini-3.8-flash-high` (Antigravity,
dodany tego samego dnia) — pliki Sparka. Próbowany recenzent przejmuje swoje
pliki, jeśli nie przegapi żadnego P1 Sola i znajdzie co najmniej tyle realnych
defektów. Research rutynowy (na Gemini — lepszy od Sparka w probe) i audyt SCSS
(na Sparku) — próba na tych samych zasadach.

Wyniki próby (uzupełniaj po każdym etapie: PBI, wspólne / tylko Spark / tylko
Sol z priorytetem, fałszywe alarmy):
- **Etap 1 — PBI #2273 BE (2026-09-23), priorytety po triażu architekta.** Sol `gpt-6-sol`
  `high` na całym diffie BE (227 s): **1 realne** — P3 `ReceiptCodePublicId.TryParse`
  przepuszcza spacje (`Guid.TryParseExact` przycina). Nie uruchomił testów (piaskownica
  read-only blokuje MSBuild).
  - **Gemini** (pliki Sparka + współtworzone, 1023 s, ~1,57 M tokenów wejścia bez cache):
    na swoich plikach **2 realne, których Sol nie miał** (P2 brak testu handlera: zły
    `publicId` → `RegisterFailureAsync`; P3 parsowanie `publicId` wewnątrz transakcji),
    1 fałszywy alarm (puste/uszkodzone logo — `NOT NULL` i jedyna ścieżka zapisu przez
    normalizator), **przegapił** Solowe P3 ze spacjami; poza zakresem 2 realne P3
    (`SymbolBank`: `when (Count == 1)`, pusta lista) — obie znalazł też Spark. Jego
    poprawka `GetBaseException()` była błędna (przy >1 wyjątku zwraca sam `AggregateException`).
  - **Spark** `xhigh` (pliki Sonneta, 546 s): **5 realnych P3, żadnego wspólnego z Solem**
    (dwa w `SymbolBank` j.w., tautologiczny test `RequiredVersion`, bramka strefy ciszy
    zależna od kolejności `ResultPoints` ZXing — możliwa pusta zieleń, test SQL sprawdza
    obecność `@AccountId`, nie predykat), **5 odrzuconych** (m.in. `/Subtype /ImageMask` —
    w PDF `ImageMask` to klucz, nie podtyp; strumienie obrazów nie wchodzą do ObjStm).
  - Kryterium etapu: żaden próbowany nie przegapił P1 Sola (Sol P1 nie miał), obaj
    znaleźli więcej realnych defektów niż Sol na swoich plikach → **etap zaliczony obu**.
    Uwaga: Spark sypie P2 na higienie — priorytety zawsze z triażu, nie z raportu.
  - **Bramka Astra `max`** (cały diff BE po korektach, 496 s): **1 realne P2, którego nie miał
    nikt z trójki** — kod `XXX-XXX-XXX` w pasie szerokości bloku (45,1 mm) zawija się przy
    szerokich znakach alfabetu (`WWW-WWW-WWW` = 52,2 mm) i pas o stałej wysokości gubi drugą
    linię bez błędu (~1 kod na 60 000). Astra odtworzyła to renderem Release — ślepi recenzenci
    tekstu tego nie zobaczą. Potwierdza sens bramki końcowej przy feature'ach z renderem.
  - **Spark na poprawce Sonneta po Astrze (K4, 318 s):** 3 realne P3 w teście regresji (brak
    asercji środka, próg za blisko pomiaru, pionowa asercja próżna przy przycięciu), 4 odrzucone —
    w tym **dwa „P1”** (szerokość warstwy z niejawnego rozciągania, kruche pokrycie pionowe),
    obalone dowodem wykonawcy: 0 różnic pikseli na 108 kuponach przed/po. Spark bez uruchamiania
    zawyża priorytet hipotez o zachowaniu biblioteki — przy triażu szukaj dowodu, który je rozstrzyga.

- **Etap 2 — Bug #2284 BE (2026-09-23), zakleszczenie odczytu partii z generowaniem.** Diff:
  3 pliki SQL + handler (Spark), infrastruktura testów na prawdziwym SQL Serverze + testy + CI
  (Sonnet `tester`). Sol `gpt-6-sol` `high` na całym diffie (132 s): **0 znalezisk**.
  - **Gemini** (pliki Sparka, 700 s, 694 k wejścia bez cache + 3,8 M z cache, 69 k wyjścia):
    werdykt „poprawny” 0,99, **0 realnych**, 1 fałszywy alarm (P3 brak `SET NOCOUNT ON` —
    konwencja repo: 0 z 189 plików SQL repozytoriów go używa). Trafnie rozdzielił role łatki
    (odczyt w transakcji leczy POST, dwa zdania — pozostałe odczyty).
  - **Spark** `xhigh` (pliki Sonneta, 282 s): **0 realnych, 10 znalezisk** — P1 sporne
    (przypadek `ByAccount`, zielony przed łatką, nazwany „fałszywą zielenią”, choć czułość
    dowodziła czerwień `ByJob`/`ById` z 1205), 3× P2 fałszywe (`Dispose` jako rollback —
    `DapperWrapper.Dispose` wycofuje transakcję; `ClearAllPools` nie przerywa połączeń w użyciu;
    „czerwień nie mówi 1205” — mówi komunikat wyjątku), 2× P2 sporne (RCSI nieprzypięte;
    zapisy handlera nieprzypięte do transakcji — luka sprzed Buga), 4× P3 higiena.
  - Kryterium etapu: Sol nie miał P1, żaden próbowany go nie przegapił, realne 0 ≥ 0 →
    **etap formalnie zaliczony obu**. Spark drugi raz zawyża priorytety (P1 na udokumentowanej
    decyzji) — triaż obowiązkowy. Recenzja testów po zamrożeniu ma sens tylko dla defektów:
    każda zmiana pliku testu wymusza powtórzenie cyklu czerwony → zielony.

**Why:** Codex doszedł od 21.09 wieczór do 23.09 rano z 24 do 59 % tygodnia,
a Spark stał prawie pusty; Astra jako stały recenzent zjadłaby tydzień Codexa
w 2–3 feature'y.

**How to apply:** po każdym etapie próby dopisz wiersz wyników; po trzecim
etapie rozstrzygnij wg kryterium i zaktualizuj regułę 13, tabelę ról
i skill `implement-ado-feature-zebrani`. Powiązane:
[[zuzycie-tokenow-trzech-silnikow-na-dysku]],
[[codex-wiadomosc-wazy-tyle-ile-effort]], [[brief-nie-awansuj-jednego-pomiaru-na-regule]].
