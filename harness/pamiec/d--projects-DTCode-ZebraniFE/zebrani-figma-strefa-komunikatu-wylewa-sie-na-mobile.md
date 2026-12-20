---
name: zebrani-figma-strefa-komunikatu-wylewa-sie-na-mobile
description: Strefa komunikatu w kartach auth ma FIXED 400 i na karcie mobilnej 328 px jest przycinana - defekt dziedziczy sie przez klonowanie wzorca
metadata: 
  node_type: memory
  type: project
  originSessionId: 23cfd034-8f9f-456c-a9e9-f1400d6cc93f
  modified: 2026-09-06T18:59:14.430Z
---

W `Zebrani/ResetPasswordCard` (plik Figma Zebrani.pl) instancja `Strefa komunikatu` ma
szerokość **`FIXED 400`**. Karta mobilna ma 328 px, więc komunikat **wylewa się poza
kartę i zostaje przycięty** — ginie przycisk zamknięcia i końcówki wierszy. Wykryte
2026-09-06 przy budowie makiet potwierdzenia adresu; naprawione (na `FILL`) **tylko**
w nowych zestawach `Zebrani/ConfirmEmailCard` i `Zebrani/RejectAccountCard`.

**`Public/ResetPassword` nadal ten defekt ma, a `Public/Login` i `Public/Register`
prawdopodobnie też** — nie zostały sprawdzone. Do zgłoszenia jako osobny bug.

Przy okazji: komponent `Messages` z biblioteki marki ma **przycisk zamknięcia** i nie ma
właściwości, która by go wyłączała. Na makiecie oznacza to, że ostrzeżenie o
nieodwracalności da się zamknąć, zostawiając samą barwę — czyli dokładnie to, czego
zakazuje wymóg „nieodwracalności nie wolno nieść samym kolorem". W kodzie problemu nie
ma, bo `p-message` ma `closable` domyślnie wyłączone; to defekt biblioteki w Figmie.

**Why:** Defekt dziedziczy się przez klonowanie — a klonowanie wzorca jest tu zalecaną
techniką ([[figma-zamrozony-czarny-fallback]], [[zebrani-figma-file-layout]]). Skopiujesz
go, nie zauważywszy, bo na szerokim ekranie nie widać niczego złego.

**How to apply:** Klonując kartę auth jako wzorzec nowego ekranu, **sprawdź
`layoutSizingHorizontal` instancji `Strefa komunikatu`** i ustaw `FILL`, zanim zbudujesz
resztę wariantów. Dowód bierz ze zrzutu wariantu mobilnego, nie desktopowego.
