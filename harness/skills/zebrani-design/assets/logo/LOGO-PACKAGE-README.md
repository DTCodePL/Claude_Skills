# Pakiet logo Zebrani.pl — A1

Status pakietu: **do weryfikacji właściciela biznesowego**.

Pakiet rozwija wybrany kierunek A1: znak `Z` z dwoma organicznymi wycięciami inspirowanymi pasami zebry jest pierwszą literą nazwy `Zebrani.pl`. W pełnym logotypie kropka oddzielająca nazwę od `.pl` ma kolor Wasabi.

![Podgląd wariantów logo](zebrani-logo-warianty.svg)

## Kolory

| Rola | HEX | Użycie w logo |
| --- | --- | --- |
| Ink | `#122126` | logotyp i znak na jasnym tle |
| Cream | `#FFF9ED` | logotyp i znak na ciemnym tle |
| Wasabi | `#B7E34B` | kropka przed `.pl` w wariancie dwukolorowym |

Kolory są zgodne z [proponowanym systemem kolorów UI](../../../architektura-techniczna/system-kolorow-ui.md).

## Którego pliku użyć

| Kontekst | Zalecany plik |
| --- | --- |
| jasne lub kremowe tło | [`zebrani-logo-on-light.svg`](zebrani-logo-on-light.svg) |
| ciemne tło Ink | [`zebrani-logo-on-dark.svg`](zebrani-logo-on-dark.svg) |
| druk lub technika jednokolorowa na jasnym tle | [`zebrani-logo-mono-ink.svg`](zebrani-logo-mono-ink.svg) |
| druk lub technika jednokolorowa na ciemnym tle | [`zebrani-logo-mono-cream.svg`](zebrani-logo-mono-cream.svg) |
| mały element UI na jasnym tle | [`zebrani-symbol-on-light.svg`](zebrani-symbol-on-light.svg) |
| mały element UI na ciemnym tle | [`zebrani-symbol-on-dark.svg`](zebrani-symbol-on-dark.svg) |
| favicon i ikona na nieprzewidywalnym tle | [`zebrani-favicon.svg`](zebrani-favicon.svg) lub [`favicon.ico`](favicon.ico) |

Nazwy `on-light` i `on-dark` określają **tło docelowe**, a nie kolor samego pliku.

## Warianty SVG

Pliki SVG są samowystarczalne: nie zawierają tekstu, fontów ani osadzonych obrazów rastrowych. Logotyp i znak są zapisane jako krzywe.

| Rodzina | Warianty |
| --- | --- |
| pełny logotyp | `on-light`, `on-dark`, `mono-ink`, `mono-cream` |
| sam znak `Z` | `on-light`, `on-dark` |
| ikona aplikacji / favicon | Cream jako stałe tło, znak Ink |

SVG jest formatem pierwszego wyboru dla strony, aplikacji, prezentacji i materiałów do druku. Skaluje się bez utraty jakości i nie wymaga osobnego pliku dla każdego rozmiaru.

## Rozmiary PNG

PNG mają przezroczyste tło, z wyjątkiem ikon aplikacji, które celowo używają stałego tła Cream.

| Rodzina | Dostępne rozmiary |
| --- | --- |
| pełny logotyp `on-light` i `on-dark` | wysokość `24`, `32`, `40`, `48`, `64`, `96`, `128`, `256` px |
| pełny logotyp monochromatyczny | wysokość `32`, `64`, `128`, `256` px |
| sam znak `Z` na kwadratowym, przezroczystym polu | `16`, `24`, `32`, `48`, `64`, `96`, `128`, `180`, `192`, `256`, `512`, `1024` px |
| ikona aplikacji z tłem Cream | `16`, `32`, `48`, `180`, `192`, `512` px |
| `favicon.ico` | wbudowane `16`, `32`, `48` px |

Nazwy plików pełnego logotypu zawierają wysokość, np. `zebrani-logo-on-light-h48.png`. Nazwy plików znaku zawierają bok kwadratowego pola, np. `zebrani-symbol-on-dark-192.png`.

## Minimalny rozmiar cyfrowy

- pełny logotyp: `24 px` wysokości;
- sam znak: `16 × 16 px`;
- poniżej `24 px` wysokości nie należy używać pełnego napisu — należy przejść na sam znak albo faviconę z tłem.

Rozmiary `16`, `24`, `32` i `48 px` zostały uwzględnione w eksporcie właśnie po to, aby kontrolować czytelność dwóch wycięć w znaku.

## Zasady użycia

1. Zachowuj proporcje pliku; nie rozciągaj logo niezależnie w pionie i poziomie.
2. Nie zmieniaj koloru Wasabi kropki w wariantach dwukolorowych.
3. Nie dodawaj obrysu, cienia, gradientu ani dodatkowego tła do przezroczystych wariantów.
4. Nie składaj ponownie napisu z fontu. Pliki SVG są źródłem geometrii logotypu.
5. Na tle zdjęciowym wybierz wariant zapewniający czytelny kontrast albo zastosuj kontrolowaną powierzchnię pod logo.
6. W interfejsie tekst alternatywny dla informacyjnego logo powinien brzmieć `Zebrani.pl`; dekoracyjne powtórzenie logo powinno mieć pusty tekst alternatywny.

## Struktura pakietu

- siedem produkcyjnych plików wektorowych SVG leżących bezpośrednio w tym katalogu;
- [`png/`](png/) — dwie ikony aplikacji wymagane w tej zmniejszonej paczce design systemu; pełne 54 eksporty rastrowe pozostają w [kanonicznym pakiecie logo](../../../zasoby/identyfikacja-wizualna/logo/README.md);
- [`zebrani-logo-warianty.svg`](zebrani-logo-warianty.svg) — plansza porównawcza;
- [`favicon.ico`](favicon.ico) — favicon wielorozmiarowa;
- [`logo-assets.json`](logo-assets.json) — maszynowy manifest z rozmiarami, sumami SHA-256 i listą plików;
- [`build-logo-assets.mjs`](../../../zasoby/identyfikacja-wizualna/logo/build-logo-assets.mjs) — powtarzalny generator pełnego pakietu w kanonicznym katalogu zasobów.
- [`verify-logo-assets.mjs`](../../../zasoby/identyfikacja-wizualna/logo/verify-logo-assets.mjs) — kontrola kompletności, rozmiarów, sum, kolorów, warstw favicony i czystości SVG pełnego pakietu.

## Źródło i odtwarzalność

Źródłem geometrii jest zaakceptowany kierunek A1 w pliku [`logo-a1-z-pasy.png`](../../../zasoby/identyfikacja-wizualna/koncepcje-logo/logo-a1-z-pasy.png). Znak został również wyodrębniony do pliku [`logo-a1-z-pasy-ikona.png`](../../../zasoby/identyfikacja-wizualna/koncepcje-logo/logo-a1-z-pasy-ikona.png).

Generator sprawdza sumy SHA-256 obu źródeł przed eksportem, dzięki czemu nie nadpisze pakietu po cichej zmianie grafiki wejściowej. Do odtworzenia ścieżek i PNG używa lokalnie zainstalowanych narzędzi `potrace@2.1.8` oraz `@resvg/resvg-js@2.6.2`; zależności nie są częścią aplikacji ani jej paczki produkcyjnej.
