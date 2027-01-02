---
name: zebrani-nowy-wyglad-decyzje
description: Decyzje właściciela o nowym wyglądzie Zebranych (Epic ADO 4108) — ekrany z 2026-12-29, ekrany sprzedaży przyjęte w całości 2027-01-02, pomysły w backlogu
metadata:
  type: project
---

Właściciel zdecydował 2026-12-29 na podstawie klikalnych prototypów Astry. Praca w Azure DevOps: Epic #4108, Feature #4109, PBI #4110–#4119.

- **Robimy:** pulpit właściciela, zakup, klienci, sprzedawcy, sprzedawca przy kasie, kody QR, ustawienia konta, administrator.
- **Zostaje jak dziś:** karty klienta (wyjątek niżej) oraz kreator i zmiana progu.
- **Wyjątek z 2026-12-30:** rozwinięta karta poziomów dostaje nowy wygląd, PBI #4183 pod #4109 (wybór właściciela). Wariant A, jedna metaliczna bryła; kafelki nieaktywnych poziomów bez własnych kolorów. Na PRE od 1.47.0 (2026-12-30), czeka na testy Piotra. Pięć poziomów z nazwą od 8 liter stoi po dwa w rzędzie także na komputerze.
- **Obie karty klienta mają wyglądać i zachowywać się tak samo** (właściciel, 2026-12-30, PBI #4202): te same rozmiary tekstu i ikon, wzorem jest karta poziomów; kreska ze znakiem Zebranych nad „Pokaż kod” na obu, także zwiniętych; przy rozwijaniu nic u góry się nie przesuwa; rozwijanie płynne, historia bez skoku. Porównuj zawsze też stan zwinięty.
- **Lewe menu i nagłówek panelu (właściciel, 2026-12-31): wariant A „Jasna rama”, wdrożony w 1.50.0 (PBI #4209).** Aparat w zwiniętym menu: tak. Animacje: pierwsza z trzech wersji Astry („Dopracowana”; „Przysłona” i „Czytnik kart” odrzucone). Zaznaczenie w zwiniętym menu **bez obrysu**, mimo mojej rekomendacji i kontrastu tła ok. 1,1:1 — nie zgłaszaj tego ponownie jako błędu. B „Bilety” i C „Pieczątka” odrzucone. Podgląd wybranego ruchu jest w załączniku PBI. Właściciel chciał tu „nowoczesnych, ładnych fancy animacji” i **wszystkich zgód z góry w planie**.
- Zakup w krokach idzie od razu do aplikacji, bez pokazywania kilku osobom.
- Błędy pod polem i małe podpisy: 14 px (wcześniej, 21 grudnia, zostawało 12).
- Mail o zmianie progu nie pokazuje starego progu.
- Makiety powstały przed implementacją, obok starych; stare usuwamy po zakończeniu implementacji (właściciel, 2026-12-29, zmienia wcześniejsze „razem z ekranem”). Gdzie są: [[figma-nowy-wyglad-obok-starych]].
- Zebra pojawia się na pustych i końcowych ekranach.
- Kolejność: #4107 (sześć kratek na kod z SMS-a) przed Zakupem #4113 i Ustawieniami #4118.
- #2034 (podział kodu ekranu zakupu) robimy razem z #4113.
- Limonkowy napis „Podstawy” w kreatorze to osobny Bug #4180, bo kreator zostaje jak dziś.
- Przyciski (właściciel wybrał wersję 2, propozycję Astry): sama ikona z dymkiem tylko do obsługi widoku (strzałki, plus i minus, trzy kropki, zamknięcie, oko przy haśle, motyw), reszta z napisem, także „Pokaż PIN”; równe szerokości. Reguła jest w #4110.
- Dwa ołówki na jednej karcie są „mylące”: wizytówka w Ustawieniach ma jeden, a numer telefonu zmienia się w oknie „Dane konta”. „Usuń konto” to napis z koszem w środku.
- Animacje: każdy PBI ekranu (#4112–#4119) ma w kryteriach akceptacji sekcję „Ruch” z czasami i w załączniku podgląd `ruch-<ekran>.html` z przyciskami „Odtwórz”. Właściciel sam zaproponował takie wycinki HTML w zadaniach.

## Ekrany sprzedaży (Feature #4274, właściciel 2027-01-02: „Wszystko tak”)

- Strona główna, „Dla firm”, zakup, rozbudowa planu, utrzymanie, zaległość, odnowienie i Pulpit: przyjęte w całości i od 2027-01-02 na PRE (aplikacja 1.56.0, serwer 1.47.0). PBI #4275–#4284 czekają na testy Piotra.
- „O nas” jest ukryte w menu i stopce, dopóki nie powstanie strona (#1897).
- Nagłówki w jednym kolorze obowiązują też na stronach klientów. Strzałki w przyciskach i „·” na pozostałych ekranach usuwa #4405 (Feature #4404).
- Pomysły w backlogu (Epic #2017), żaden nie jest zleconym zadaniem. Robić: #4413 wybór z cennika przechodzi do zakupu, #4415 oszczędność za rok na Pulpicie, #4417 pytanie o powód po anulowaniu. Na później: #4419 wybór programów, które wracają, #4421 przerwa sezonowa.
- Nie zgłaszaj jako błędów: po płatności na „Kup” nie ma automatycznego przejścia do kreatora; „Cofnij anulowanie” działa od razu; zgoda zostaje zaznaczona, gdy ktoś sam zmieni miejsca albo okres; „−/+”, strzałki wierszy i rozwijania oraz kłódka przy przycisku płatności zostają; daty na Pulpicie są bez roku.

**Why:** pierwsze propozycje gubiły funkcje i były zbyt zachowawcze; te ekrany właściciel obejrzał i wybrał sam.

**How to apply:** przy PBI z #4109 nie pytaj ponownie o te sprawy i nie proponuj przebudowy kart klienta (poza #4183 i #4202) ani kreatora. Prototypy: załącznik HTML w #4109 i `D:\projects\DTCode\_robocze\zebrani-audyt-nowe-zasady\` (plik `.zachowaj`); generator podglądów ruchu: `skrypty/wycinki/` (`buduj.py`, `test.mjs`). Prototypy sprzedaży: `D:\projects\DTCode\_robocze\zebrani-sprzedaz\wynik\` (plik `.zachowaj`). Zob. [[zebrani-menu-zostaje-po-lewej]], [[zebrani-pola-jasne-i-dopracowany-ruch]], [[zebrani-telefon-polski-maska]], [[teksty-jedno-zdanie]], [[zebrani-koncepcje-wygladu-tylko-astra]].
