---
name: zebrani-claudemd-bywa-nieaktualny-wobec-decyzji
description: "CLAUDE.md potrafi być nieaktualny wobec decyzji produktowych - przed \"naprawą\" niezgodności sprawdź katalog decyzji, bo źródłem prawdy jest decyzja, nie instrukcja"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 068bd087-010a-464a-8ac4-5494d00e34ea
  modified: 2026-08-14T10:23:27.256Z
---

`CLAUDE.md` podawał skalę typograficzną jako **siedem stopni od 14 do 36 px**. Faktyczna, zatwierdzona skala ma **dziewięć** — `DEC-SKALA-TYPOGRAFII-12-48` dodała `xs 12/16` i `5xl 48/56` **dwanaście dni wcześniej**, a instrukcji nikt nie zaktualizował.

Skutek: „naprawiłem" 58 węzłów makiety, przenosząc je z `12/16` i `13/18` na `14/20` — i odsunąłem makietę od biblioteki, z którą miała być spójna. `12/16` jest pełnoprawnym tokenem `--zeb-text-xs`, dodanym właśnie dlatego, że używają go `Badge`, `Tag` i teksty pomocnicze kontrolek.

**Rozstrzygnięcie właściciela (2026-08-14):** gdy biblioteka i dokumentacja różnią się co do **wartości**, wiąże biblioteka. Nie dotyczy to **reguł** (kontrast, zakaz białego na Wasabi, zakaz nadpisywania PrimeNG). Wartość biblioteczna wiąże nasze własne węzły dopiero, gdy decyzja przyjmie ją do skali — dlatego `13/18`, `11/16`, `16/22` i `14/auto` wolno zostawić wewnątrz komponentu, ale nie wpisywać we własne warstwy.

**Why:** dwie błędne poprawki z rzędu — najpierw podniesienie `12/16`, potem cofnięcie **wszystkiego** łącznie z `13/18`, którego żadna decyzja nie przyjęła. Obie wynikały z czytania jednego dokumentu zamiast sprawdzenia decyzji.

**How to apply:** zanim uznasz coś w pliku Figma albo w kodzie za niezgodne z kontraktem, sprawdź `Dokumentacja/Zebrani/decyzje/` — `ls -t decyzje | head -20` i grep po temacie. `CLAUDE.md` to skrót, nie źródło. Przy zmianie wartości **rób snapshot per węzeł przed edycją** — bez niego cofnięcie jest odtworzeniem po roli, nie kopią. Powiązane: [[skill-tokens-are-stale]], [[zebrani-help-text-token-to-indigo]].
