---
name: gus-bir-niewazna-sesja-zwraca-pustke
description: GUS BIR 1.1 przy nieważnej sesji zwraca pusty samozamykający się element wyniku, a nie ErrorCode — zmierzone
metadata:
  type: reference
---

Odpytanie `DaneSzukajPodmioty` z nieważnym identyfikatorem sesji (`sid`) zwraca
`<DaneSzukajPodmiotyResult/>` — **pusty, samozamykający się element**, bez żadnego
`ErrorCode`. Zmierzone bezpośrednio na produkcyjnej usłudze 2026-09-09.

**Why:** przeglądy kodu regularnie zgłaszają, że `ErrorCode` w odpowiedzi „może oznaczać
wygasłą sesję", więc mapowanie go na `NotFound` rzekomo gubi ponowne logowanie i cache'uje
fałszywy wynik. To nieprawda dla tej usługi: wygasła sesja nie idzie ścieżką `ErrorCode`,
tylko pustej odpowiedzi — a tę obsługuje osobna gałąź z ponownym logowaniem i jedną ponówką.
`ErrorCode` oznacza faktyczny brak podmiotu.

**How to apply:** gdy ktoś (człowiek albo przegląd) podniesie ten zarzut przy
`GusSubjectParser` / `GusBir1Registry`, nie przebudowuj obsługi błędów — zmierz ponownie
tym samym sposobem (zapytanie z wymyślonym `sid`) i pokaż odpowiedź. Uwaga na drugi
szczegół: regularne wyrażenie wyłuskujące wynik nie dopasuje elementu samozamykającego się,
więc `ExtractResult` zwraca wtedy `null` — i to jest w porządku, bo dalej liczy się właśnie
„pusto". Dotyczy [[zebrani-be-analizatory-ograniczaja-ksztalt-dto]].
