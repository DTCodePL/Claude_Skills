---
name: feedback_ui_change_requires_figma
description: Każda zmiana UI w kodzie musi być odzwierciedlona w Figmie (design = źródło prawdy)
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7ac9b1e4-f877-4a43-b320-deefee7c3510
---

Gdy zmieniasz UI w kodzie (nowy/zmieniony komponent, modal, układ, sekcja formularza),
MUSISZ wprowadzić tę samą zmianę w pliku Figma projektu — design i kod mają być spójne.

**Why:** Figma jest źródłem prawdy dla designu; rozjazd kod↔Figma psuje handoff, makiety
przestają opisywać realny produkt, a testerzy/PM porównują do nieaktualnego ekranu.

**How to apply:** Po (lub w ramach) implementacji zmiany UI użyj skilli figma
(`figma:figma-use` + `figma:figma-generate-design`) i [[reference_figma_file]] (key
aF4IGcuZGCT2rgdl1o9E7g) — odbuduj/zaktualizuj odpowiedni ekran/komponent w Figmie tokenami
design-systemu. Traktuj krok „update Figma" jako część definicji ukończenia zadania UI,
nie jako opcjonalny dodatek. Dotyczy też fixów bugów, które zmieniają wygląd
(np. [[project_buyer_invoice_data_refactor]], modal rozszerzenia floty #624).
