---
name: figma-rownolegli-wykonawcy-pokazuja-rozbebeszony-plik
description: "Kilku subagentow przebudowujacych rownolegle te sama sekcje zostawia plik widocznie zepsuty przez kilkanascie minut, a wlasciciel patrzacy na Figme na zywo oglada ten stan i uznaje go za wynik"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-12T07:52:06.700Z
---

Przebudowa sekcji rozbita na trzech równoległych wykonawców trwa kilkanaście minut i przez cały ten czas plik jest **widocznie rozbebeszony**: jedni skończyli, drudzy są w połowie, komponenty są już zmienione, a ramki jeszcze nie. Właściciel patrzący na Figmę na żywo zobaczy zapadnięte kolumny i uciekające elementy — i słusznie uzna to za wynik pracy.

Zmierzone 2026-08-12 przy cofaniu onboardingu: właściciel przysłał zrzuty rozsypanego kroku 2 i napisał „nie jest naprawione", podczas gdy plik był już poprawny — jego zrzuty pochodziły ze stanu sprzed kilku minut.

**How to apply:** Zanim odpalisz równoległych wykonawców na sekcji, którą ktoś ogląda, **uprzedź o tym jednym zdaniem** i podaj, że stan pośredni będzie wyglądał na zepsuty. Przy pracy na żywo z właścicielem rozważ szeregowanie zamiast zrównoleglania — kilkanaście minut dłużej jest tańsze niż utrata zaufania do wyniku. Kiedy dostajesz zrzut z zarzutem, **najpierw sprawdź aktualny render**, a dopiero potem dyskutuj: zrzut mógł się zestarzeć, zanim dotarł.

Powiązane: [[figma-render-nie-jest-dowodem]], [[figma-green-audit-false-positives]].
