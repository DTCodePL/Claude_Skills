# Figtree — pliki fontu Zebrani.pl

Ten katalog zawiera samodzielnie hostowane pliki fontu zatwierdzonego w dokumencie [`PROD-TYPOGRAFIA`](../../../produkt/typografia.md):

- `Figtree-Variable.woff2` — styl normal, zmienna oś `wght` `300–900`;
- `Figtree-Italic-Variable.woff2` — styl italic, zmienna oś `wght` `300–900`;
- `OFL.txt` — SIL Open Font License 1.1.

## Pochodzenie

Pliki WOFF2 pochodzą z [oficjalnego repozytorium Figtree](https://github.com/erikdkennedy/figtree), z katalogu [`fonts/webfonts`](https://github.com/erikdkennedy/figtree/tree/master/fonts/webfonts). Wersja jest przypięta do commita [`032dfa7fe219ef3a02890d6d3add84eacc9aebfe`](https://github.com/erikdkennedy/figtree/commit/032dfa7fe219ef3a02890d6d3add84eacc9aebfe). Licencja pochodzi z oficjalnego wpisu Figtree w [Google Fonts](https://github.com/google/fonts/tree/main/ofl/figtree).

Pobrano: `2026-08-01`.

Produkcja korzysta z lokalnych kopii. Nie odwołuj się do Google Fonts ani innego CDN w arkuszu aplikacji.

| Plik | SHA-256 |
| --- | --- |
| `Figtree-Variable.woff2` | `6B96CE6D4783658F09E2B92D468DA8E542D57AA6E4BC461AB2E7AE71565FDC64` |
| `Figtree-Italic-Variable.woff2` | `3662C283ABF0E68597358415C802C2E01390E9577C170DA5563709A844DB45C4` |
| `OFL.txt` | `140D37233E7F3CE7313798BEFA9600893BCCEAF41A55FA0FA5AD52F7F657A268` |

## Warunek publikacji

Oba pliki muszą renderować style normal i italic, wagi `400`, `500`, `600`, `700` oraz pełny zestaw:

`ĄĆĘŁŃÓŚŹŻ ąćęłńóśźż`

Zdanie kontrolne:

`Zażółć gęślą jaźń. Właściciel konfiguruje program, a sprzedawca nalicza 7 z 10 pieczątek.`

Zmiana któregokolwiek pliku wymaga ponownej kontroli glifów, osi `wght`, Light/Dark oraz ramek `1280×720` i `360×530`.
