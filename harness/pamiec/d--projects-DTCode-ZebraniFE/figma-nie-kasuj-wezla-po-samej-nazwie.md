---
name: figma-nie-kasuj-wezla-po-samej-nazwie
description: "findOne po nazwie trafia w instancję zamiast w komponent i zgłasza sukces kasacji, która się nie odbyła"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 152187d4-2e5a-4680-b212-ba5300708aa1
  modified: 2026-08-10T17:50:01.555Z
---

Nigdy nie kasuj węzła Figmy znalezionego wyłącznie po nazwie. **Zawsze filtruj po `type`**, a przy kasowaniu komponentu najpierw policz jego instancje.

2026-08-10: skrypt `figma.root.findOne((n) => n.name === 'Zebrani/Sellers/PinReveal')` miał usunąć zestaw wariantów. Węzłów o tej nazwie było w pliku kilka — zestaw, jego warianty i instancje na ekranach. Skrypt zwrócił `usunieto 1508:10681`, a ten węzeł nadal istniał. Godzina poszła na ustalenie, czy coś zostało osierocone (nie zostało).

**Why:** `remove()` nie zwraca potwierdzenia, więc skrypt raportuje sukces na podstawie tego, że **coś** znalazł, a nie że usunął właściwą rzecz. Raport wykonawcy powtarza ten fałszywy sukces, bo nie ma czym go zweryfikować.

**How to apply:** Kasując komponent: `findOne((n) => n.type === 'COMPONENT_SET' && n.name === '…')`. Najpierw zinwentaryzuj instancje przez `getMainComponentAsync()`, potem kasuj **najpierw ekrany albo ramki zawierające instancje, dopiero potem komponent** — odwrotna kolejność tworzy sieroty w trakcie. Po kasacji zweryfikuj trzy rzeczy naraz: brak węzłów o tej nazwie, zero osieroconych instancji w **całym dokumencie**, oraz obecność listy kontrolnej węzłów, których zadanie nie miało prawa tknąć. Skasowany wariant zabiera ze sobą instancje — patrz [[figma-variant-deletion-orphans-instances]].
