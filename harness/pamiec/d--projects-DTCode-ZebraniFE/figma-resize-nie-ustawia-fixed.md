---
name: figma-resize-nie-ustawia-fixed
description: W Figmie resize() przestawia dziecko auto-layoutu na FIXED tylko gdy realnie zmienia rozmiar — kontrola szerokości daje fałszywą zieloną bramkę
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2459deef-4479-4d67-af18-46e89b8bfd4d
  modified: 2026-08-07T20:25:28.772Z
---

`resize()` na dziecku auto-layoutu przestawia `layoutSizingHorizontal` na `FIXED` **tylko wtedy, gdy faktycznie zmienia rozmiar**. Jeżeli naturalna szerokość `HUG` przypadkiem równa się docelowej, `resize()` jest operacją pustą i węzeł **zostaje przy `HUG`** — bez błędu i bez śladu.

**Ustawiaj `layoutSizingHorizontal` jawnie.** Nigdy nie polegaj na `resize()` jako sposobie wymuszenia `FIXED`.

**Why:** 2026-08-07, tabela `Zebrani/Customers/Table` (`868:1843`). Komórka `Akcje` miała `padding 24 + Button 44 + padding 24 = 92`, czyli dokładnie zamierzoną szerokość kolumny — więc `resize(92, h)` nic nie zrobił i 24 komórki zostały przy `HUG`. Audyt szerokości świecił na zielono, bo szerokość **była** poprawna. Defekt był uśpiony do chwili, gdy kolejne zadanie opróżniło komórkę: kolumna skurczyłaby się do 48 px i rozjechała siatkę wspólną dla nagłówka i wszystkich wierszy o 44 px. Korelacja była zupełna — jedyna kolumna, której naturalna szerokość równała się docelowej, była jedyną wadliwą.

**How to apply:** po zbudowaniu wiersza tabeli audytuj `layoutSizingHorizontal`, a nie `width` — mierzenie skutku zamiast właściwości, która ten skutek wymusza, daje fałszywą zieloną bramkę wszędzie tam, gdzie treść przypadkiem ma docelowy rozmiar. Dowodem naprawy nie jest odczyt wartości, tylko **test behawioralny**: zmień zawartość komórki i sprawdź, czy szerokość została. Powiązane: [[figma-hidden-frames-dont-reflow]], [[figma-green-audit-false-positives]].
