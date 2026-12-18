## Faza 4c — Przegląd zgodności dokumentacji z implementacją (przed bramą)

Czytasz ten plik przed bramą, razem z sekcją «Faza 4c» z `fazy-projektu.md`.

Po recenzjach fal, bramce końcowej i wszystkich ich poprawkach — gdy kod jest
w stanie, który pokażesz na bramie — sprawdzasz, czy dokumentacja opisuje to,
co faktycznie zaimplementowano. Dziennik rozbieżności łapie to, co ktoś
zauważył; przegląd łapie to, czego nikt nie zgłosił. Faza obowiązuje w każdym
zadaniu, także w refaktorze i w Bugu — refaktor bez zmiany zachowania kończy
się macierzą bez rozbieżności z uzasadnieniem, nigdy pominięciem fazy.

**Zakres — w obie strony:**

- **dokument → kod:** każde twierdzenie dokumentów z mapy i dokumentów
  zmienionych w tym zadaniu, w zakresie zadania — zachowanie, stany ekranu,
  napisy (tekst dokumentu wobec plików tłumaczeń projektu — patrz Fakty
  projektu, «i18n» — i komunikatów BE),
  walidacje i limity, komunikaty błędów, kontrakt API, uprawnienia, przypadki
  brzegowe — ma pokrycie w kodzie;
- **kod → dokument:** każde zachowanie, napis i reguła z diffu, widoczne dla
  użytkownika albo istotne biznesowo, jest opisane w źródle prawdy, nie
  w kopii (§10 i §14 instrukcji repo `Dokumentacja`).

**Wykonawca przeglądu** — kwalifikowany i wybrany wg kroków 1–2 Fazy 2: tylko
odczyt repozytoriów kodu i repo `Dokumentacja`; jawny model/native effort,
uzasadnienie, pewność, alternatywy i status dostępności; inna rodzina niż
autor zmian dokumentacji w tym zadaniu (Fable nie recenzuje). Brief zawiera
mapę dokumentacji i dziennik rozbieżności, listy zmienionych i nowych plików
kodu z obu repo (`git diff --name-only HEAD` + `git status --porcelain -uall`)
oraz plików dokumentacji, kryteria akceptacji PBI/Buga, polecenie
przeczytania `AGENTS.md` i stosowania `INSTRUKCJA-DLA-AI.md` z katalogu
dokumentacji projektu (patrz Fakty projektu, «Dokumentacja»)
oraz wymagany format wyniku. Linia bez gita (Muse, Gemini) dostaje te
listy od architekta. Jeden przebieg obejmuje cały zakres; gdy przekracza
budżet briefu (reguła 15), dzielisz po grupach
dokumentów — każda grupa w całości, z całym kodem, który ją realizuje. Przy
diffie do ~5 plików i jednym–dwóch dokumentach przegląd robisz sam (reguła 11),
w tym samym formacie.

**Wynik — macierz zgodności (format obowiązkowy):**

| Dokument › sekcja (id, `status`) | Twierdzenie albo zachowanie | Kod (`plik:linia`) | Werdykt | Proponowana akcja |
| --- | --- | --- | --- | --- |

Werdykty: `zgodne` · `dokument nieaktualny` (kod celowo robi co innego) ·
`kod odbiega` (rację ma dokument) · `brak w dokumencie` · `brak w kodzie`.
Rozbieżność to jeden wiersz; `zgodne` podajesz liczbą per sekcja, żeby było
widać, że każda sekcja mapy została sprawdzona. Każdy werdykt inny niż
`zgodne` recenzent sprawdza w pliku przed zgłoszeniem (jak P0/P1 w Fazie 4b).

**Triaż — Twój, nie recenzenta:**

1. `dokument nieaktualny` / `brak w dokumencie` → wpis do dziennika i brief
   dokumentacji (dokument `zatwierdzony` — datowana rewizja do zatwierdzenia
   na bramie). Gdy rozbieżność dotyczy decyzji produktowej, której właściciel
   nie podjął, to pytanie do właściciela, nie rewizja z domysłu.
2. `kod odbiega` / `brak w kodzie` → defekt: brief korekty do linii autora
   (Faza 4b, pkt 2), potem dowód (diff + lint + testy, przy zmianie UI
   `browser-check`).
3. Sporne (nie wiadomo, czy rację ma kod, czy dokument) → pytanie do
   właściciela w raporcie bramy; sprzeczność między dokumentami →
   `kwestie-otwarte/` (§13).
4. Fałszywy alarm → jedno zdanie dlaczego.

Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 4c».

**Odbiór fazy:** każdy wiersz rozbieżności rozstrzygnięty; w dzienniku
zostają co najwyżej wpisy `czeka na właściciela`; diff repo `Dokumentacja`
przeczytany przez Ciebie (`git diff` i `git status --porcelain` — w tym repo
też bywa cudza praca w toku, więc odbierasz wyłącznie pliki tego zadania);
raport zmian dokumentacji w formacie §17 instrukcji repo (zmieniono,
sprawdzono, wpływ, nierozstrzygnięte, decyzje człowieka). Poprawka kodu
z tej fazy, która zmienia zachowanie, wraca do przeglądu — na swojej delcie,
nie na całym feature'ze.
