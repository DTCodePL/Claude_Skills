---
name: brief-nie-awansuj-jednego-pomiaru-na-regule
description: "Najczęstszy błąd w briefach do subagentów — liczba zmierzona w jednym miejscu wpisana jako reguła dla całości; podawaj wzór i kryterium, nie wynik"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T22:11:40.010Z
---

**Nie wpisuj do briefu liczby zmierzonej w jednym miejscu jako reguły dla całości.** Podawaj **wzór, kryterium albo sposób wyprowadzenia**, i każ wykonawcy wyprowadzić wartość z danych.

Podczas migracji ikon 2026-08-23 ten sam błąd powtórzył się **siedem razy** i za każdym razem wykonawca zatrzymał się i go obalił:

| Liczba w briefie | Skąd naprawdę pochodziła | Rzeczywistość |
| --- | --- | --- |
| „38 glifów, 1 689 instancji" | jedna strona | 61+ glifów, 4 268+ instancji po 4 z ~40 stron |
| „proporcja 0,75" | jeden glif (`check-circle`) | rozrzut 0,573–0,833; ryczałt zepsułby 36 z 38 |
| census 474/620/609/72 | założenie rozłączności | kategorie zachodzą; 78 operacji → 260 instancji |
| „609 instancji w powłokach" | jedna strona | ~3 500 na wszystkich stronach `Logged/*` |
| „odstęp 6 → 7,5" | jedna pastylka | odstępy to 4/6/8/10; wymaganych 19 różnych wartości |
| „ikony niemigrowalne" | lista pięciu przykładów | kryterium `mainComponent.remote` — 609 z 681 było migrowalnych |
| „glify Community mają grubszą kreskę" | wrażenie ze zrzutu | przy zrównanym ink-u kreska identyczna lub cieńsza |

**Why:** liczba z jednego pomiaru wygląda w briefie tak samo autorytatywnie jak liczba zmierzona na całości — a wykonawca nie ma jak ich odróżnić, jeśli nie napiszesz, skąd pochodzi. Dwa razy taka liczba **zbiegła się przypadkiem** z prawdą lokalną („dokładnie 38 nazw" na badanej stronie), co wygląda na potwierdzenie i utrwala błąd. Definiowanie klasy **przez przykłady zamiast przez kryterium** kosztowałoby tu 90% zasięgu migracji.

**How to apply:**

1. Przy każdej liczbie w briefie napisz, **skąd pochodzi i na jakiej próbie** — „zmierzone na stronie X" to co innego niż „zmierzone na całości".
2. Gdy reguła zależy od zmiennej wielkości, podaj **wzór**, nie wynik: „kompensacja = odstęp + skurcz ÷ liczba luk", nie „odstęp 7,5".
3. Klasy definiuj **kryterium sprawdzalnym programowo** (`mainComponent.remote`, współczynnik ≤ X), nigdy listą przykładów.
4. Gdy nie znasz granicy — **każ ją wyprowadzić z danych i nazwać wprost**, zamiast zgadywać ósmą liczbę.
5. Wpisuj klauzulę „jeśli założenie jest błędne, ZATRZYMAJ SIĘ i zgłoś" oraz sekcję raportu „co uważasz za błędne w tej specyfikacji". To ona wyłapała wszystkie siedem.
6. **Wymagaj weryfikacji odczytem po zapisie**, nie tylko braku wyjątków — patrz [[figma-instancja-nie-hydratuje-po-swapcomponent]].
7. **Nie cytuj zakresu z cudzego raportu jako zadania.** Raport jest sygnałem, nie pomiarem; przepisany do briefu dziedziczy swoje błędy i wraca jako fałszywe „zrobione". Zlecaj **audyt odwrotny** — „znajdź wszystko, co NIE należy do zbioru dozwolonego" — zamiast listy wartości do znalezienia. Zmierzone 2026-08-23: lista czterech stopni rampy Cream, gdy nieaktualnych było dziesięć; „~65 miejsc", gdy było 78 do naprawy i 144 do świadomego zostawienia.

8. **Nigdy nie przepisuj DECYZJI właściciela jako FAKTU o artefakcie.** To najcięższy wariant tego błędu, bo znosi możliwość wykrycia. Zmierzone 2026-08-24: właściciel rozstrzygnął „jednolita rampa 800/300", ja wpisałem do briefu i do pamięci „biblioteka niesie 800/300" — a biblioteka trzymała 700/400. Wykonawca odczytał plik, zobaczył rozjazd i **zatrzymał całe zadanie**; gdyby zaufał briefowi, wpisałby do `FIGMA_TOKEN_MAP` mapowanie na nieistniejący stan i jedyny mechanizm wykrywający ten rozjazd zacząłby kłamać. Pisz **„właściciel zdecydował X, artefakt jest dziś w stanie Y, zweryfikuj Y odczytem"** — nigdy jednego zamiast drugiego. Odróżniaj też **stan zatwierdzony w decyzji** od **stanu artefaktu**: potrafią się rozjechać i wtedy artefakt jest regresją, nie źródłem prawdy.

**Osobno — to samo dotyczy PYTAŃ DO WŁAŚCICIELA, nie tylko briefów.** Zestaw opcji, który przedstawiasz do decyzji, jest taką samą hipotezą jak liczba w briefie — i tak samo bywa niepełny. Zmierzone 2026-08-24: zapytałem „naprawić czy skasować `inverse-text`", zakładając dwie możliwe role; plik pokazywał trzecią (token **bez przypisanej roli**, z pustym opisem, udokumentowany wartością zamiast funkcji). Właściciel rozstrzygnął na podstawie mojego niepełnego zestawu, a wykonawca zatrzymał się i to wyłapał.

**Zasada:** gdy wykonawca pokaże, że stan faktyczny nie mieści się w żadnej z przedstawionych opcji, **wróć do właściciela z nową informacją**, zamiast wtłaczać rzeczywistość w starą decyzję. Decyzja podjęta przy niepełnym obrazie nie jest wiążąca dla przypadku, którego nie obejmowała — a jej „dziedziczenie" wygląda jak konsekwencja, będąc w istocie zignorowaniem dowodu. Dopisz też do opcji możliwość odwrócenia wcześniejszego rozstrzygnięcia i nazwij ją legalną zmianą zdania, żeby właściciel nie czuł się związany własną poprzednią odpowiedzią.

**Osobno — orkiestracja przy współdzielonym artefakcie generowanym.** Gdy kilku agentów pracuje równolegle w tym samym repozytorium, a któryś przebudowuje **artefakt binarny** (archiwum, paczka), przebudowa **zapieka stan pośredni cudzej pracy** i nie da się go potem rozdzielić. Dwie zasady: **szereguj przebudowę albo zleć ją jednemu wykonawcy na końcu**, oraz **weryfikuj `git diff` wobec `HEAD`, nie diffem samego generatora** — ten drugi z konstrukcji nie pokaże zmiany już wcześniej zapieczonej. I **mów wykonawcom, że pracują równolegle**; bez tego nie mają jak tego uwzględnić.

Powiązane:  [[figma-odcisk-musi-czytac-wagi-obrysu]].
