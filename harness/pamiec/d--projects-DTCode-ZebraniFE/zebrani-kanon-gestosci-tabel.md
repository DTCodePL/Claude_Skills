---
name: zebrani-kanon-gestosci-tabel
description: "Liczby dla nowoczesnej tabeli w Zebrani (po makiecie właściciela 2026-08-20): wiersz 56, naglowek 40 WERSALIKAMI 12 SemiBold, miekka plakietka, jedna ramka zamiast trzech"
metadata:
  node_type: memory
  type: project
---

Ustalone 2026-08-20 po researchu i przebudowie `Logged/Admin/Users`. Pierwsza wersja miała wiersze 64 px, nagłówki WERSALIKAMI 12 SemiBold, kontrolki 48 px i wypełnione znaczniki — właściciel produktu ocenił to jako „śmierdzi 2010 rokiem" i miał rację.

**Progi gęstości (zewnętrzne, zbieżne w kilku źródłach):** compact `28–32`, standard `36–40`, comfortable `48–52`. Linear stoi na `36`. Poniżej `28` znikają cele dotykowe.

**Nasz kanon:**

| Element | Wartość | Uwaga |
| --- | --- | --- |
| Wiersz z komórką dwuliniową | **52 px** | padding 8/16; jedna kolumna dwuliniowa (tożsamość), reszta jednoliniowa |
| Nagłówek tabeli | **36 px** | padding 8/16 |
| Etykieta nagłówka | **12 px Regular, zdaniowa, `secondary-text`** | NIE wersaliki, NIE SemiBold |
| Awatar w wierszu | **24 px** | 32 px to rozmiar karty, nie wiersza |
| Miernik | **40×4 px** | plus liczba tekstem obok |
| Kropka statusu | **8 px**, promień 4 | tylko przy odstępstwie; przy normie pusty slot 8 px, żeby tekst się równał |
| Ramki | **jedna** — karta 1 px + dwie włosowe kreski (pod filtrami, nad stopką) | tabela bez własnej ramki i promienia, wiersze pełnoszerokie |

**Zero wypełnionych znaczników w tabeli.** Kolor niesie kropka `8 px`, znaczenie niesie tekst. To rozwiązuje przy okazji problem kontrastu: kropka to element graficzny (próg 3:1, wszystkie nasze przechodzą), a etykieta idzie `default-text` (>11:1). Miękki tint z `danger-text` nie przechodzi w żadnym motywie — patrz [[zebrani-danger-text-nie-dziala-na-messages-error]].

**Ograniczenia biblioteki, zmierzone:**
- `Input` ma `Size=Small` = **36 px wysokości, ale nadal 16 px tekstu**. Aura trzyma bazę 16 px we wszystkich rozmiarach — nowoczesne 13–14 px w kontrolce jest nieosiągalne bez decyzji o presecie.
- `Dropdown` **nie ma osi Size**; da się go zmniejszyć do 36 px przez `resize` + padding 6 na wewnętrznej ramce.
- Każdy `TH` z biblioteki niesie **własny obrys górny i dolny 1 px oraz szare wypełnienie** — bez wyzerowania dostajesz podwójną kreskę i szary pas nagłówka, czyli dokładnie wygląd 2010.

**Why:** wrażenie „stary system" nie bierze się z jednej rzeczy, tylko z sumy: wersaliki + szary pas nagłówka + potrójna ramka + wypełnione plamy + 64 px wiersze. Każde z osobna wygląda niewinnie.

**How to apply:** przy każdej nowej tabeli zacznij od tych liczb, a potem sprawdź trzy rzeczy w bibliotece: obrysy TH, wypełnienie TH i rozmiar kontrolek. Powiązane: [[figma-biblioteczne-komorki-maja-wlasna-geometrie]], [[zebrani-wasabi-na-torze-jest-niewidoczny]].

**Uzupełnienie 2026-08-20 — dwa stopnie pisma nigdy nie stoją w jednej linii.** `● Wygasły zawieszone` (14 px + 12 px obok siebie) właściciel produktu ocenił jako „wszystko się zlewa" i miał rację: różnica stopnia w poziomie nie tworzy hierarchii, tylko szum — oko nie ma gdzie zrobić cięcia. Ta sama para ustawiona **pionowo** czyta się od razu jako fakt i jego doprecyzowanie.

Reguła: **jedna linia = jeden stopień pisma.** Kwalifikator schodzi do drugiej linii, wcięty o szerokość kropki plus odstęp (u nas 16 px), żeby stał pod etykietą, a nie pod znacznikiem. Przy wierszu 52 px mieszczą się dwie linie (20 + 16 + padding 8/8) — czyli stackowanie **nic nie kosztuje w gęstości**.

Przy okazji wypadł miernik `40×4 px` obok liczby `4 z 5`: trzeci element w tej samej linii, a liczba i tak niosła całą informację.

**Korekta 2026-08-20 (wieczór) — właściciel produktu dostarczył makietę docelową i ona wygrywa z „zero wypełnionych znaczników".** Stan konta wraca do **miękkiej plakietki**: tło `Semantic/utility/{sev}-transparent`, ikona w `utility/{sev}-background`, etykieta 12 px w `text/default-text`. Zmierzone — przechodzi w obu motywach:

| Tint | Light | Dark |
| --- | --- | --- |
| `success-transparent` | tło `#f0fdf4`, etykieta 12,87 · ikona 4,79 | tło `#14532d`, etykieta 8,97 · ikona 5,23 |
| `warning-transparent` | `#fff7ed`, 12,69 · 4,88 | `#7c2d12`, 9,22 · 4,14 |
| `danger-transparent` | `#fef2f2`, 12,31 · 5,91 | `#7f1d1d`, 9,86 · 3,62 |

**Klucz: etykieta idzie `default-text`, nie `*-text`.** Kolorowa etykieta na miękkim tincie wypada 4,2–4,35 w kilku kombinacjach, czyli poniżej progu. Kolor niesie **ikona** (próg 3:1) — i tylko ona.

Wiersz urósł do **56 px**, bo doszła kolumna zaznaczenia (44 px) i awatar 28 px. Nagłówek 40 px, etykiety **WERSALIKAMI 12 SemiBold** — tak chce makieta; wcześniejsza zmiana na zapis zdaniowy została cofnięta decyzją właściciela.
