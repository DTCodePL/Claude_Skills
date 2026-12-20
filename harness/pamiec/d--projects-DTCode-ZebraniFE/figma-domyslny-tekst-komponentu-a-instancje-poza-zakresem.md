---
name: figma-domyslny-tekst-komponentu-a-instancje-poza-zakresem
description: "Zmiana domyślnego tekstu komponentu (np. tytuł Headera) zmienia też instancje spoza zakresu, które go dziedziczą — brief musi je rozstrzygnąć, inaczej wykonawca przypnie stary napis"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 6f03e54d-3842-45b1-8302-3fe6ce1bb983
  modified: 2026-11-09T14:10:06.295Z
---

Gdy brief Figmy każe zmienić **domyślny tekst komponentu głównego** (np. tytuł `Layout/Logged/Desktop/Header`
z „Programy” na „Karty”), zmiana trafia też do każdej instancji, która ten tekst **dziedziczy** — również na
stronach spoza obszaru zmiany. W PBI #2873 (2026-11-09) wykonawca (`wykonawca` Sonnet `high`), chcąc „nie
ruszać właściciela”, przypiął w 42 takich instancjach nadpisanie ze **starym** napisem „Programy” (nakładka
zmiany abonamentu ×36, ramka stanu po zalogowaniu ×6) — napisem, którego żadna podstrona aplikacji już nie ma.
Potrzebna była korekta K1 („Ustawienia” pod nakładką abonamentu, „Karty” w ramce po zalogowaniu).

**Why:** brief rozróżniał tylko „obszar klienta → zmień” i „reszta → zostaw”; instancja dziedzicząca nie
pasuje do żadnej z tych klas, a „zostaw” wykonawca odczytał jako „zachowaj dawną treść”.

**How to apply:** przy zmianie domyślnego tekstu komponentu brief zawiera regułę dla instancji dziedziczących
spoza zakresu: najpierw skrypt odczytu listuje instancje bez nadpisania tego pola (strona, ramka), a decyzja
o napisie każdej grupy zapada w briefie z dokumentacji (np. tytuł podstrony, którą ekran pokazuje pod spodem).
Zakaz przypinania napisu, którego aplikacja już nie ma. Powiązane: [[figma-instancja-narzuca-geometrie]],
[[parafraza-pbi-nie-zastepuje-dokumentu]].
