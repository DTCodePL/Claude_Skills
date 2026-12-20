---
name: figma-hidden-frames-dont-reflow
description: Zapis na itemSpacing nie przelicza auto-layoutu w ramkach visible=false — bramka kontrolna świeci na zielono przy niepełnej robocie
metadata: 
  node_type: memory
  type: reference
  originSessionId: 0fe4a5fc-abb5-4fb2-85da-d16ac310a956
  modified: 2026-08-07T12:41:50.162Z
---

Sztuczka wymuszająca przeliczenie auto-layoutu w Figmie — zapis `itemSpacing` na inną wartość i z powrotem — **nie działa na ramkach `visible = false`**. Ramka zostaje przy starej wysokości, mimo że dziecko zostało poprawnie usunięte albo dodane.

Naprawa: `visible = true` → wymuś przeliczenie → `visible = false`. Na koniec **sprawdź, że żadna ramka nie została widoczna** — widoczna grupa roli w wariancie konta bez tej roli to defekt krytyczny, nie kosmetyka.

**Why:** 2026-08-07, przy usuwaniu pozycji „Ustawienia" z `Layout/Logged/Desktop`, 8 z 16 wariantów zostało przy wysokości 194 zamiast 158. Tablica `bledy` skryptu była **pusta**, więc bramka kontrolna zgłosiłaby sukces przy niepełnej robocie. Wyłapało to dopiero ręczne porównanie zwróconych wysokości z tabelą oczekiwanych. Na stronie mobilnej `17:5` ten sam skrypt zadziałał za pierwszym razem — problem jest **niedeterministyczny między stronami**, więc nie da się go założyć ani wykluczyć z góry.

**How to apply:** każdy skrypt zmieniający dzieci auto-layoutu musi **zwracać wysokości po zmianie**, a brief musi podawać oczekiwane wartości, żeby dało się je porównać. Bramka „lista błędów jest pusta" niczego nie dowodzi — dowodzi dopiero zgodność liczb.

**Pochodna — posprzątana 2026-08-07.** Ta sama klasa stalości siedziała w 48 ukrytych ramkach (`Firma`, `Grupa/Administracja`, `Wejście/Obsługa sklepu` × 16 wariantów × 2 strony) i została naprawiona tym samym cyklem. Kontrola po naprawie: **32/32 warianty zgodne z regułą widoczności**, zero ramek pozostawionych trwale widocznych. Jedyne, co zostało: rail `Firma` (`532:1296` / `532:1349`) ma 64 × 252 z tekstem 16 px szerokości — to **inna przyczyna** (`layoutSizingHorizontal = FILL` w ramce 64 px, więc nazwa firmy zawija się po znaku), a nie stalość; rail zgodnie z dokumentacją nigdy nazwy firmy nie pokazuje.

**Kontrola po każdej takiej naprawie jest obowiązkowa:** grupa roli widoczna wtedy i tylko wtedy, gdy nazwa wariantu zawiera tę rolę. Ramka zostawiona widoczna pokazuje użytkownikowi menu, do którego nie ma uprawnień.

Powiązane: [[zebrani-figma-file-layout]], [[figma-green-audit-false-positives]].
