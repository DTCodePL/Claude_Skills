---
name: figma-green-audit-false-positives
description: "Trzy zachowania Figma Plugin API, przez które kontrola techniczna przechodzi na zielono, mimo że makieta jest zepsuta"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 4fb954dc-1f16-42b5-a66a-03d685ade51f
  modified: 2026-08-11T19:19:45.224Z
---

Kontrola „czy paint jest związany zmienną", „czy węzeł jest FILL" i „czy komponent ma wszystkie dzieci" **potrafi przejść na zielono na zepsutej makiecie**. Trzy przyczyny, wszystkie potwierdzone empirycznie 2026-08-03 przy budowie makiet rejestracji:

1. **`setBoundVariableForPaint` zostawia w paincie kolor zastępczy `{0,0,0}`**, jeżeli paint startował od czerni. Węzeł ma poprawny wpis w `boundVariables.fills`, więc test obecności metadanych przechodzi, a element renderuje się jako **czarna belka**. Naprawa: najpierw wpisz do paintu `variable.resolveForConsumer(node).value`, dopiero potem zwiąż. Test musi **porównywać kolor paintu z wartością rozwiązaną**, nie sprawdzać samego wiązania.

2. **Ukryty węzeł zawsze raportuje `layoutSizingHorizontal === 'FIXED'` i nie da się go przestawić na `FILL`** — ukryte dzieci nie uczestniczą w auto-layoucie, więc przypisanie jest ciche i bezskuteczne. Skanowanie komponentu „w poszukiwaniu FIXED" zgłosi dziesiątki fałszywych trafień, jeśli nie odfiltrujesz `visible === false`. Odwrotnie: realny defekt szerokości znajdziesz **tylko na węzłach widocznych**.

3. **`figma.skipInvisibleInstanceChildren` domyślnie jest `true`.** Ukryte węzły wewnątrz instancji nie istnieją w `.children` ani w `findAll`, więc audyt „przeszedłem cały podgraf" przechodzi po niepełnym drzewie. Ustaw `false` na początku każdego skryptu kontrolnego.

4. **`every()` na pustej tablicy zwraca `true`.** Audyt, który najpierw filtruje węzły, a potem asertuje ich zawartość, przy **złej nazwie filtra** zwraca komplet zielonych potwierdzeń z zera węzłów. Zmierzone 2026-08-09: filtrowanie instancji po nazwie wariantu zamiast po nazwie komponentu dało pustą listę i trzy fałszywe `true`. **Audyt musi najpierw asertować liczebność zbioru, dopiero potem jego zawartość** — `if (found.length !== oczekiwane) throw`. Ta sama pułapka dotyczy `filter().length === 0` jako dowodu „nie ma usterek".

5. **Dziecko ukryte przez własność boolowską znika z lustrzanego poddrzewa instancji całkowicie.** Nie ma go w `.children`, nie ma w `findAll`, a `getNodeByIdAsync('I<instancja>;<wezel>')` zwraca `null`. Nie istnieje węzeł, na którym dałoby się odczytać `visible === false` — polecenie „sprawdź odczytem, że jest ukryte" jest niewykonalne. Dowód równoważny: `componentProperties['<Nazwa>#id'].value === false`, liczba dzieci rzędu i jego szerokość. Zmierzone 2026-08-11 na własności `Strzalki` w `PreviewFrame`.

6. **Odsłonięcie ukrytej gałęzi trzeba czytać PRZED przywróceniem widoczności.** Ukryta grupa daje się odsłonić (`visible = true`), a jej wnętrze staje się wtedy w pełni dostępne — ale jeżeli w tym samym skrypcie przywrócisz `visible = false`, a odczyt (`txt.characters`) zostawisz w obiekcie `return`, skrypt padnie na `Node with id... not found`. Węzeł dematerializuje się w chwili ukrycia. Kolejność: odsłoń → odczytaj/zapisz do zmiennych → ukryj → zwróć zmienne. Zmierzone 2026-08-18 przy dokładaniu pozycji „Kody QR" do 34 wariantów layoutu zalogowanego. **Zanim zaczniesz kombinować, spróbuj `figma.skipInvisibleInstanceChildren = false`** — punkt 3 tej notatki opisuje właśnie to i bywa tańszy niż odsłanianie.

7. **`setProperties` przelicza nadpisany `fills`.** Pozycja menu w layoucie ma `fills` na liście `overriddenFields` z wartością `[]`; mimo to przełączenie wariantu (`State: 'Selected'`) podmienia paint na wypełnienie wariantu, razem z wiązaniem zmiennej. Nie trzeba malować ręcznie — i nie trzeba się bać, że nadpisanie zablokuje stan aktywny.

Dodatkowo: **`setProperties` na ukrytej zagnieżdżonej instancji przywraca jej `visible = true`.** Ustawienie właściwości wariantu na ukrytym elemencie odsłania go i zmienia wysokość rodzica — trzeba przywrócić widoczność ręcznie i sprawdzić wysokość po operacji. **`resize()` kasuje `primaryAxisSizingMode='AUTO'`**, więc kolejność „resize, potem sizing" jest odwrotna niż intuicyjna.

**Why:** Audyt oparty wyłącznie na tych sprawdzeniach przepuścił w tej sesji dwa realne defekty: siedemnaście paintów renderujących się na czarno (miernik siły hasła) oraz pięć tekstów zgód o stałej szerokości 376–400 px, przycinanych o 120 px na makiecie mobilnej 280 px. Oba wyszły dopiero **na obejrzanym zrzucie**, nie ze skryptu.

**How to apply:** Skrypt kontrolny nigdy nie zamyka zadania sam — **zrzut obejrzany oczami zamyka zadanie**, skrypt tylko zawęża, gdzie patrzeć. Do briefu subagenta wpisuj wprost obie rzeczy: skrypt z porównaniem koloru do `resolveForConsumer` ORAZ osobne zrzuty pojedynczych wariantów w pełnej rozdzielczości (zrzut całego zestawu w zmniejszeniu ukrywa ucięty tekst). Sprawdzaj przepełnienie jako `child.width > parent.width - paddingi` na węzłach widocznych, przy **najwęższej** szerokości, w jakiej komponent będzie użyty — nie tylko w tej, w której go zbudowano. Powiązane: [[figma-autolayout-default-white-fill]], [[zebrani-figma-file-layout]], [[figma-measure-text-before-fixed-width]].
