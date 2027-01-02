---
name: figma-indeks
description: "pułapki API use_figma i pliku Zebrani.pl w Figmie (warianty, instancje, auto-layout, tokeny, eksport)"
metadata:
  node_type: memory
  type: reference
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-26T17:56:16.163Z
---

Podindeks MEMORY.md — jedna linia na wpis; pliki leżą w tym samym katalogu.

- [Struktura pliku Figma Zebrani.pl](zebrani-figma-file-layout.md) — fileKey, strony, fundament zmiennych
- [Najpierw PrimeNG, potem rysowanie](primeng-first-in-figma.md) — sprawdź bibliotekę przed budową własnego
- [Nowy widok zaczyna się od instancji layoutu](figma-views-start-from-layout-instance.md) — header/stopka/szuflada = instancja
- [Eskalacja encji w opisach Figmy](figma-description-entity-escaping.md) — bez apostrofów i & w component.description
- [Białe tło nowych ramek w Figmie](figma-autolayout-default-white-fill.md) — createAutoLayout bez fills psuje dark mode
- [Bez podpisów nad ramką w Figmie](figma-no-label-above-frame.md) — nazwę rysuje Figma; kontekst w description
- [Zmierz tekst, zanim ustawisz FIXED width](figma-measure-text-before-fixed-width.md) — „na oko” szerokość rozjeżdża układ
- [Zielony audyt nie dowodzi niczego](figma-green-audit-false-positives.md) — paint bywa czarny; findAll pomija ukryte dzieci
- [Domyślne wartości komponentów PrimeNG w Figmie](figma-primeng-library-defaults.md) — Tag `ban`, Button ON, Input circle-off
- [Komponent treści leży na stronie swojej funkcji](figma-content-components-on-feature-page.md) — Components = atomy
- [Layouty publiczne mają prawdziwe sloty](figma-layout-public-real-slots.md) — ekran = instancja layoutu, treść w slocie
- [Animacji nie da się zapisać w instancji](figma-motion-not-in-instances.md) — ekran animowany odepnij; sloty nietrwałe
- [Krycie paintu przepada po cichu](figma-paint-opacity-silently-dropped.md) — node.opacity; surface/* niesymetryczne
- [Skasowany wariant zabiera ze sobą instancje](figma-variant-deletion-orphans-instances.md) — instancje idą za wariantem i tracą wiązania
- [Logotyp maluje szerzej, niż mierzy](figma-brand-logo-ink-exceeds-box.md) — Brand/Logo: 120px vs ink 153px
- [Ukryte ramki nie przeliczają auto-layoutu](figma-hidden-frames-dont-reflow.md) — bramka zielona mimo braków w robocie
- [resize() nie ustawia FIXED](figma-resize-nie-ustawia-fixed.md) — layoutSizingHorizontal poprawny mimo HUG
- [Obrót auto-layoutu psuje trzy rzeczy](figma-obrot-auto-layoutu-psuje-trzy-rzeczy.md) — SPACE_BETWEEN zjada itemSpacing
- [Instancja narzuca geometrię](figma-instancja-narzuca-geometrie.md) — resize/layoutMode ignorowane; slot TD = 40px
- [Render z Figmy nie jest dowodem](figma-render-nie-jest-dowodem.md) — eksport niepowtarzalny; audytuj strukturalnie
- [Odcisk musi czytać wagi obrysu](figma-odcisk-musi-czytac-wagi-obrysu.md) — audyt sprawdza tylko wypisane; przeszło 3x
- [Nie kasuj węzła po samej nazwie](figma-nie-kasuj-wezla-po-samej-nazwie.md) — findOne bez filtra typu; fałszywy sukces kasacji
- [Zamrożony czarny fallback](figma-zamrozony-czarny-fallback.md) — paint renderuje literał; zasiewaj rozwiązaną
- [Zestaw wariantów nie rośnie za wariantem](figma-zestaw-wariantow-nie-rosnie.md) — COMPONENT_SET przycina mimo poprawnej wysokości
- [Ikona maluje własne tło](figma-ikona-maluje-wlasne-tlo.md) — PrimeIcons fills = kwadrat; koloruj VECTOR
- [Timeout w Figmie nie znaczy brak zmian](figma-timeout-nie-znaczy-brak-zmian.md) — atomowość dot. błędu, nie timeoutu
- [query nie łyka spacji w nazwie](figma-query-nie-lyka-spacji-w-nazwie.md) — cichy null, nie błąd; szukaj children.find
- [Odcisk musi testować kolizje](figma-odcisk-musi-testowac-kolizje.md) — nazwy/rozmiary nie dowodzą braku nakładania
- [combineAsVariants gubi tryby i nazwy](figma-combineasvariants-gubi-tryby-i-nazwy.md) — trzy pułapki; rozszerzenie zrywa instancje
- [Tryby nie utrwalają się wsadowo](figma-tryby-nie-utrwalaja-sie-wsadowo.md) — jedna para/wywołanie; odczyt kontrolny, ponawiaj
- [Pusta ramka HUG ma widmową wysokość](figma-pusta-ramka-hug-ma-widmowa-wysokosc.md) — slot bez dzieci: 100px, zawyża wysokość
- [textAutoResize na pustym tekście zamraża szerokość](figma-textautoresize-na-pustym-tekscie-zamraza-szerokosc.md) — najpierw treść
- [Getter definicji własności rzuca przy duplikatach](figma-componentpropertydefinitions-rzuca-przy-duplikatach.md) — atomowy skrypt
- [Pasek postępu na pikselach kłamie](figma-pasek-postepu-fixed-w-torze-fill-klamie.md) — procent wierny tylko przy szerokości
- [Równolegli wykonawcy pokazują rozbebeszony plik](figma-rownolegli-wykonawcy-pokazuja-rozbebeszony-plik.md) — stan pośredni
- [Najbliższa instancja, nie najdalsza](figma-najblizsza-instancja-nie-najdalsza.md) — pętla w górę udaje fałszywy defekt
- [Mobilne ramki nie reflowują](figma-mobilne-ramki-nie-reflowuja.md) — layoutMode NONE; treść się wylewa
- [LevelRow nie schodzi poniżej ~360 px](figma-levelrow-nie-schodzi-ponizej-360.md) — PrawaGrupa 195px zapada nazwę do 21px
- [Siatki zawijanej nie da się wyjustować](figma-siatka-zawijana-nie-daje-sie-wyjustowac.md) — SPACE_BETWEEN/layoutGrow psują
- [Rozszerzanie zestawu wariantow: piec pulapek](figma-rozszerzenie-zestawu-przez-appendchild.md) — clone() gubi właściwości/obrys
- [Nowe węzły nie renderują się](figma-nowe-wezly-nie-renderuja.md) — 1x1 / absoluteRenderBounds null = leniwe rysowanie
- [Wskaźnik aktywnej pozycji menu](figma-wskaznik-aktywnej-pozycji-jest-zapieczony.md) — od 21.12 ukryty Wskaznik w każdym wierszu; ekran: State=Selected + visible
- [Dzieci instancji ładują się leniwie](figma-dzieci-instancji-ladowane-leniwie.md) — swapComponent gubi połowę wariantów
- [Addon Input-group nie ma obrysu](figma-input-group-addon-bez-obrysu.md) — pole zeruje krawędź; promienie: 4 pole, 8 karta
- [Biblioteczne komórki mają własną geometrię](figma-biblioteczne-komorki-maja-wlasna-geometrie.md) — TH gubi sortowanie
- [Widoczność propaguje się między wariantami](figma-widocznosc-propaguje-sie-miedzy-wariantami.md) — Light odsłania też Dark
- [Instancja nie hydratuje po swapComponent](figma-instancja-nie-hydratuje-po-swapcomponent.md) — pętla po pustce raportuje sukces
- [Konsument zwraca migawkę publikacji](figma-konsument-zwraca-migawke-publikacji.md) — biblioteka 800/300, plik 700/400
- [Klon wektora w komponencie zapada się w instancji](figma-klon-wektora-w-komponencie-zapada-sie-w-instancji.md) — kopie zlewają
- [Siatki układu nie widać w eksporcie](figma-siatki-ukladu-niewidoczne-w-eksporcie.md) — layoutGrids cudzej biblioteki niewidoczne
- [Tryb ciemny Mail nadpisywał pustą kolekcję](figma-tryb-ciemny-mail-nadpisywal-pusta-kolekcje.md) — kolory w innej kolekcji
- [layoutSizing kłamie na ukrytych węzłach](figma-layoutsizing-klamie-na-ukrytych-wezlach.md) — getter FIXED, setter nie zapisuje
- [Strefa komunikatu wylewa się na mobile](zebrani-figma-strefa-komunikatu-wylewa-sie-na-mobile.md) — FIXED 400 w 328px
- [findAllWithCriteria omija instancje](figma-findallwithcriteria-omija-instancje.md) — spis użyć wychodzi pusty
- [primary-text w Figmie to Wasabi, nie tekst](figma-primary-text-to-nie-kolor-tekstu.md) — kolor tekstu niesie default-text
- [Muti-Select ma chipy tylko w Active](figma-multiselect-chipy-tylko-w-active.md) — Active+Focused=false+styl obrysu z Default
- [Klon strony Mail/* przez loadAsync](figma-klon-strony-mail-przez-loadasync.md) — wzorzec PaymentAttemptFailed (auto-layout)
- [PersonCard: karuzela + PinCells Rozmiar](figma-personcard-karuzela-i-pincells-rozmiar.md) — boole Karuzela/Pokaz wiecej
- [clone() ekranu ląduje na stronie, nie w sekcji](figma-clone-ekranu-laduje-na-stronie-nie-w-sekcji.md) — appendChild przed x/y; zrzut całej sekcji
- [MultiSelect z biblioteki nie ma placeholdera](figma-multiselect-bez-placeholdera.md) — Default i Active bez chipów = 0 dzieci; stan pusty tylko słownie
- [Ukrycie dziecka slotu usuwa węzeł](figma-ukrycie-dziecka-slotu-usuwa-wezel.md) — visible=false na HUG z instancjami w slocie = cichy brak; usuwaj jawnie
- [Domyślny tekst komponentu a instancje poza zakresem](figma-domyslny-tekst-komponentu-a-instancje-poza-zakresem.md) — dziedziczące instancje rozstrzyga brief; nie przypinaj starego napisu (PBI #2873, K1 ×42)
- [description tylko na komponentach](figma-description-tylko-na-komponentach.md) — ramka: annotations; resetOverrides zdejmuje warianty
- [Przeniesienie ramki w slocie psuje ID dzieci](figma-przenoszenie-ramki-w-slocie-psuje-id.md) — render OK, API wskazuje cały ekran; wstawiaj świeżą kopię
- [Nowy wygląd stoi obok starych makiet](figma-nowy-wyglad-obok-starych.md) — rama ekranu panelu z #4209, nie stary layout; sekcje „NOWY WYGLĄD (#PBI)”; stare usuwamy po implementacji #4109
- [Pułapki z budowy nowego wyglądu](figma-pulapki-z-nowego-wygladu.md) — Messages prześwituje, tekst przycisku przez characters, limity zrzutów
