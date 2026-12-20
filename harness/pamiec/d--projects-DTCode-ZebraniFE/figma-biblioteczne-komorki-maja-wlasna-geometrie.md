---
name: figma-biblioteczne-komorki-maja-wlasna-geometrie
description: "TH z biblioteki ma tekst FIXED 174 px, padding 24 i gap 16 — bez nadpisania naglowek nie rownia sie z danymi i zjada ikone sortowania"
metadata:
  node_type: memory
  type: project
---

Ustalone 2026-08-20 przy budowie tabeli `Logged/Admin/Users`.

- Instancja **`TH`** rodzi się z tekstem `layoutSizingHorizontal = FIXED` o szerokości **174 px**. W kolumnie węższej niż ~230 px tekst wypycha ikonę sortowania poza obszar przycięcia i **ikona po prostu znika** — bez błędu, bez ostrzeżenia. Lekarstwo: `text.textAutoResize='HEIGHT'` + `layoutSizingHorizontal='FILL'`.
- Ta sama instancja ma **padding 24/24 i gap 16**, podczas gdy komórki danych w tym pliku stoją na 16/16. Bez nadpisania nagłówek jest przesunięty o 8 px względem swojej kolumny.
- Po ustawieniu tekstu na FILL zmierz jego szerokość idealną (`textAutoResize='WIDTH_AND_HEIGHT'`, odczyt `width`, powrót do FILL) i dopiero wtedy dobieraj szerokość kolumny. Etykieta obcina się wielokropkiem, a to wygląda na decyzję projektową.
- Wariant przycisku to **`Style=Outline`**, nie `Outlined` — `children.find` na złej nazwie zwraca `undefined` i wywala skrypt dopiero przy `createInstance()`.
- `node.query()` **nie przyjmuje ukośnika w nazwie** (`FRAME[name=Grupa/Administracja]` → „Invalid selector"). Do nazw z `/` używaj `findAll` z predykatem.

**Why:** wszystkie cztery pułapki dają albo cichy brak elementu, albo błąd w miejscu oddalonym od przyczyny — żadna nie zgłasza się tam, gdzie popełnia się błąd.

**How to apply:** po zbudowaniu nagłówka tabeli zawsze zrób odcisk: suma szerokości kolumn, szerokość tekstu w każdym TH i obecność ikony sortowania. Powiązane: [[figma-instancja-narzuca-geometrie]], [[figma-query-nie-lyka-spacji-w-nazwie]], [[figma-resize-nie-ustawia-fixed]].
