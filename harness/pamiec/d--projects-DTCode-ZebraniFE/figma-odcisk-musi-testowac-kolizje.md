---
name: figma-odcisk-musi-testowac-kolizje
description: Audyt strukturalny sprawdzający nazwy i rozmiary przepuszcza węzły leżące jeden na drugim — testuj kolizje prostokątów rodzeństwa
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-11T08:43:10.783Z
---

Zgodność nazw, typów, rozmiarów i liczby węzłów **nie dowodzi, że układ istnieje**. Cztery elementy mogą mieć poprawne wymiary i wszystkie leżeć w punkcie (0,0).

Zdarzyło się to przy makietach Owner Onboarding 2026-08-11: podmiana instancji przez `parent.insertChild(index, fresh)` **nie przywraca `x`/`y`**, a gdy kontener nie stoi na auto-layoucie, dzieci są pozycjonowane bezwzględnie i nic ich nie rozsuwa. Nowe instancje wylądowały w (0,0) na dwunastu ramkach. Przeżyło to **dwa kolejne audyty**, bo oba śledziły nazwy i rozmiary.

**Why:** To trzecia odmiana tej samej lekcji co [[figma-odcisk-musi-czytac-wagi-obrysu]] i [[figma-green-audit-false-positives]] — zielony audyt dowodzi wyłącznie tego, co wypisuje. Kolizja jest szczególnie podstępna, bo każdy pojedynczy węzeł jest poprawny; zepsuta jest dopiero relacja między nimi.

**How to apply:** Do odcisku strukturalnego dokładaj test nachodzenia prostokątów rodzeństwa. Dwie pułapki przy pisaniu tego testu:

- **Pomijaj kontenery na auto-layoucie** — tam kolizja jest z definicji niemożliwa, więc trafienie byłoby szumem.
- **Zamierzone warstwowanie to nie kolizja.** Naiwny test na makietach z nakładkami dał 204 trafienia, z których prawie wszystkie były poprawne: przyciemnienie nad powłoką, dialog nad przyciemnieniem, kropka wewnątrz pierścienia radiowego. Zawężaj test do kontenerów **układu**, nie stosów.

Trwałą naprawą jest postawienie kontenera na auto-layoucie — wtedy układ trzyma się sam i klasa błędu znika. Łatanie współrzędnych tylko odracza problem.
