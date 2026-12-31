---
name: figma-wskaznik-aktywnej-pozycji-jest-zapieczony
description: Wskaźnik aktywnej pozycji menu w Layout/Logged/* — od 2026-12-21 każdy wiersz ma własny ukryty Wskaznik; ekran zaznacza pozycję dwoma nadpisaniami (State + visible)
metadata:
  node_type: memory
  type: project
  originSessionId: 537de48d-6b9c-4716-951a-36e0ac74f560
  modified: 2026-12-21T15:54:50.417Z
---

**Wzorzec od 2026-12-21 (PBI #3891):** w 34 wariantach `Layout/Logged/Desktop` (16), `Rail` (2) i `Layout/Logged/Mobile/Drawer` (16) każdy wiersz menu (także nagłówki grup) ma własny `Wskaznik`: `layoutPositioning=ABSOLUTE`, x=0, 3 px, wysokość wiersza (40 desktop/Rail, 48 szuflada; nagłówki 32/36), zmienna koloru, `visible=false`; wiersz ma `paddingLeft=3`; `Menuitem-Link` w komponencie zawsze `State=Default`. Ekran zaznacza swoją pozycję **dwoma nadpisaniami na tym samym wierszu**: `State=Selected` na `Menuitem-Link` i `visible=true` na `Wskazniku`. Strony bez pozycji w menu (Ustawienia, Zmiana abonamentu, Kreator) nie zaznaczają nic.

**Why:** Wcześniej geometria `Wskaznika` była zapieczona w komponencie (pełne 40 px tylko przy „Karty”/„Programy”), a w instancji `y` rzuca błędem, `resize` jest po cichu ignorowany — więc każdy ekran pokazywał dwie aktywne pozycje albo krótki pasek. Widoczność w instancji nadpisuje się normalnie, geometria nie. Ta sama klasa pułapki co [[figma-resize-nie-ustawia-fixed]] i [[figma-instancja-narzuca-geometrie]].

**How to apply:** Nowy ekran zalogowany: na wierszu swojej pozycji ustaw oba nadpisania, reszta wierszy bez zmian. Bez `ABSOLUTE` ukryty `Wskaznik` wypada z auto-layoutu i etykiety przesuwają się o 3 px. Przy odbiorze sprawdzaj, że liczba widocznych `Wskaznikow` = liczba `State=Selected` ≤ 1 i oba są w tym samym wierszu. Nowa pozycja menu: dołóż wiersz z ukrytym `Wskaznikiem` w każdym z 34 wariantów. Powiązane: [[zebrani-figma-file-layout]].
