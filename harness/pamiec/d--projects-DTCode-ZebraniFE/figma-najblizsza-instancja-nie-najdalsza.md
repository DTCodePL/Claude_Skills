---
name: figma-najblizsza-instancja-nie-najdalsza
description: "Szukając komponentu nad węzłem, pętla w górę musi zwrócić NAJBLIŻSZĄ instancję - inaczej na ekranach-instancjach layoutu zwraca cały ekran i komponent wygląda na rysowany ręcznie"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 068bd087-010a-464a-8ac4-5494d00e34ea
  modified: 2026-08-13T22:28:07.876Z
---

Idąc w górę drzewa po `parent` w poszukiwaniu instancji komponentu nad tekstem, pętla, która przy każdej instancji nadpisuje wynik (`if (p.type === 'INSTANCE') inst = p`), kończy na **najdalszym** przodku. W obszarze zalogowanym ekrany są instancjami `Layout/Logged/*`, więc wynikiem jest cały ekran 1280 px, a nie przycisk.

Objaw jest zdradliwy, bo **wygląda na prawdziwy defekt**: audyt raportuje „na desktopie przycisk nie jest instancją komponentu, tylko ręcznie złożonym kształtem", podczas gdy identyczne wywołanie na ekranie mobilnym (zwykły `FRAME`, nie instancja) zwraca poprawny przycisk. Różnica desktop/mobile w raporcie to podpis tej pomyłki, a nie różnica w pliku.

**Why:** zmarnowałem jedno ustalenie na fałszywy defekt „Dokup miejsca jest rysowany ręcznie na desktopie" — po poprawce oba ekrany miały ten sam `Severity=Secondary, Style=Filled`.

**How to apply:** w pętli w górę rób `return p` przy pierwszej instancji, nie przypisanie. Gdy raport pokazuje różnicę desktop/mobile w samym *istnieniu* komponentu, najpierw podejrzewaj własny obchód drzewa, dopiero potem plik. Powiązane: [[figma-green-audit-false-positives]], [[figma-render-nie-jest-dowodem]].
