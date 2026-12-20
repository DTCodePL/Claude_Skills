---
name: zebrani-ikony-tylko-z-primeicons-community
description: "TWARDE WYMAGANIE — ikony bierz zawsze i wyłącznie z assetu PrimeIcons (Community), w natywnych proporcjach, w każdym tworzonym mocku"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T18:17:12.561Z
---

**Ikony pochodzą zawsze i wyłącznie z assetu *PrimeIcons (Community)*.** Dotyczy **każdego** tworzonego mocku i ekranu.

Wymaganie postawione przez właściciela produktu 2026-08-23, po tym jak zbudowałem w bibliotece marki 35 komponentów opakowujących na PrimeIcons zamiast po prostu konsumować asset.

**Zakres zasady, doprecyzowany 2026-08-23 po migracji:** obowiązuje dla **treści ekranów**, nie dla **komponentów bibliotecznych**. Ikony siedzące wewnątrz komponentów zdalnych (`Input`, `Button`, `TH`, `Paginator-Icon`, `Dropdown-Input`, `Menuitem-Link`) zostają na starych ikonach Zebrani — z pliku ekranów są nietykalne, bo ich rozmiar i zawartość należą do biblioteki. **To jest ustalenie, nie zaległość** — audyt nie ma tego zgłaszać jako niezgodności.

**Jeden nazwany wyjątek:** `ellipsis-v` w menu wiersza pozostaje na Zebrani. Slot ikony narzuca zdalny `Button`, więc `resize()` na niej jest **po cichu ignorowany**, a natywne proporcje dają kropki o 37% cięższe od reszty tabeli w 99 powtórzeniach.

Konkretnie:

- **Nie buduj wrapperów, kopii ani owijek** na ikony w pliku `Primeng Design system (Zebrani)`. Biblioteka marki nie ma zawierać komponentów opakowujących cudzą bibliotekę.
- **Nie używaj starej biblioteki ikon Zebrani** (`Icons/Prime`, 241 glifów) w nowej pracy. Jest przyciętym, starszym podzbiorem — patrz [[zebrani-biblioteka-ikon-jest-przycietym-podzbiorem]].
- **Przyjmuj natywne proporcje Community** — glif rysuje się od krawędzi do krawędzi pudełka i **nie wolno tego korygować wcięciem ani opakowaniem**. Ikony Zebrani wcinały glif do ~0,75 pudełka (rozrzut 0,573–0,833), więc naiwna podmiana powiększa go o jedną trzecią.
- **Gdzie ta nadwyżka przeszkadza, zmniejsza się PUDEŁKO INSTANCJI**, nie glif. Reguła wyprowadzona z rozkładu współczynników 2026-08-23: nowe pudełko = `współczynnik × dotychczasowe`, gdy **rozmiar ≤ 16 px** albo **współczynnik ≤ 0,62**. Próg `0,62` siedzi w największej przerwie rozkładu (`times` 0,605 ↔ `arrow-up` 0,645); poniżej niej leżą wyłącznie glify z założenia rysowane małe — chevrony i rodzina `angle-*`. Przy zrównanym ink-u kreska Community jest **identyczna albo cieńsza** niż Zebrani, więc to pełne przywrócenie dzisiejszego wyglądu, nie kompromis.
- **Kontenery wolno przez to zwęzić o 3–5 px** i tak ustalono — kompensacja `itemSpacing` wymagałaby dziewiętnastu wartości niesiatkowych zamiast czystej skali `4/6/8/10` i jest odrzucona. Wysokość i rytm pionowy zostają bez zmian.
- Kolor ustawiaj na `VECTOR` **wewnątrz** instancji, nie na instancji. Glify Community przychodzą z zaszytą czernią bez wiązania — trzeba je związać z tokenem, inaczej tryb ciemny wychodzi czarny.
- Struktura wektorów bywa inna niż w Zebrani (często **jedna** ścieżka `evenodd` zamiast dwóch) — skrypt masowego kolorowania nie może zakładać liczby wektorów.

**Why:** design system marki ma opisywać markę, a nie duplikować dostawcę. Owijki mnożą byty, rozjeżdżają się z assetem przy jego aktualizacji i muszą być utrzymywane ręcznie. Konsumowanie assetu wprost nie ma tych kosztów.

**How to apply:** zanim wstawisz jakąkolwiek ikonę, sprawdź, że pochodzi z Community (klucz komponentu głównego, nie nazwa — nazwy w starej bibliotece są zgnite, `circle` zawiera grupę `radio-off`, `ellipsis-h` zawiera `ellipses-v` i odwrotnie). Dopasowuj glify porównaniem kształtu, nie nazwy. Szczegóły techniczne obu bibliotek: [[zebrani-dwie-biblioteki-ikon-inna-konwencja-pudelka]]. Powiązane: [[primeng-first-in-figma]], [[figma-ikona-maluje-wlasne-tlo]].
