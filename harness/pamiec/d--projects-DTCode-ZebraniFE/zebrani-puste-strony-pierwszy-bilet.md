---
name: zebrani-puste-strony-pierwszy-bilet
description: "Puste strony w panelu Zebranych: właściciel wybrał wersję C „Pierwszy bilet” Astry, na wszystkich pustych stronach"
metadata:
  type: project
---

Właściciel 2026-12-31 uznał puste strony (Kody QR, Sprzedawcy, Klienci) za nieładne („Np. na cały ekran i wycentrowane albo coś?”) i z trzech wersji Astry wybrał **C „Pierwszy bilet”**: zebra stoi na bilecie z tekstem i przyciskiem, w tle na całej powierzchni wzór z przyszłej treści. Zakres: **wszystkie puste strony panelu**, także Karty, Kontakty i Użytkownicy. Odrzucone: A „W centrum” i B „Dwie części kuponu” (moja rekomendacja).

**Why:** trzy bliźniacze strony miały trzy różne wyglądy, a na dużym monitorze były małą wyspą u góry.

Wdrożone w 1.53.0 (PBI #4239, 2026-12-31) na siedmiu stronach i na „Nikt teraz nie pracuje”; na drzwiach sklepu zostaje kłódka (wybór właściciela). Makiety: sekcje „NOWY WYGLĄD (#4239)”.

**How to apply:** nie proponuj ponownie A ani B. Nowa pusta strona panelu bierze wspólny układ z `src/app/shared/empty-state` i własny rysunek w tym samym stylu. Prototypy i skrypty: `D:\projects\DTCode\_robocze\zebrani-puste-ekrany\` (`.zachowaj`). Zob. [[zebrani-nowy-wyglad-decyzje]], [[zebrani-koncepcje-wygladu-tylko-astra]].
