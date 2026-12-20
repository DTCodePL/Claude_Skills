# Krok 7 — Raport końcowy

Podsumuj: projekt (code + title), ścieżkę folderu i `folderId`, liczbę utworzonych test case'ów z `seq` i tytułami, wynik przeglądu (ile zostaje, zaktualizowane `seq`, oznaczone `[Removed]` `seq` z adresami), ostrzeżenia (np. brak pola `automation`, elementy pominięte po błędzie). Linki do pojedynczych przypadków:

```
https://dtcode.eu1.qasphere.com/project/<PROJECT>/tcase/<seq>
```

**Sprzątanie.** Po pełnym `verify` bez różnic i po raporcie usuń katalog roboczy zestawu
(`Remove-Item -Recurse -Force D:\projects\DTCode\_robocze\<numer>-qas`). Treść żyje w QA Sphere — do późniejszej
poprawki `qas.py context` odczyta ją od nowa. Katalog zostaje tylko przy zestawie niedokończonym (przerwany `push`,
różnice w `verify`, poprawka czekająca na recenzję) — wtedy podaj jego ścieżkę w raporcie; po 14 dniach bez zmian
usunie go hook sesji.
