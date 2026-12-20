---
name: figma-zamrozony-czarny-fallback
description: "Związany paint renderuje swój dosłowny kolor, nie wartość zmiennej — zasiewaj paint rozwiązaną wartością, nigdy czernią"
metadata: 
  node_type: memory
  type: reference
  originSessionId: da44708b-fb7f-4603-91dc-63daefd50881
  modified: 2026-08-10T19:00:35.028Z
---

`setBoundVariableForPaint` zachowuje kolor bazowy, który mu podasz, jako **literał paintu**. Bywa, że to literał trafia do renderu, a nie wartość zmiennej — mimo że wiązanie jest poprawne i audyt czytający `boundVariables` to potwierdza. Jeśli bazą było `{r:0,g:0,b:0}`, węzeł jest czarny.

Potwierdzone pomiarem 2026-08-10: dwa przełączniki, **ten sam** `VariableID`, ta sama kolekcja, ten sam przypięty tryb — jeden renderował `#827b6f`, drugi `#000000`. Różnił je wyłącznie literał zapisany w paincie. Wcześniejszy opis („psuje się tylko na już wyrenderowanych węzłach") był błędny: trafia to również węzły tworzone od zera i jest niedeterministyczne, więc nie da się go ominąć kolejnością operacji.

**Potwierdzone ponownie 2026-08-21, tym razem na skalę i z korelacją stuprocentową.** W rejestrze Kontaktów **44 węzły** trzymały literał `#e5e5e5` przy poprawnym powiązaniu `Semantic/surfaces/band` — i **wszystkie 44 renderowały ten literał**, nie wartość zmiennej. Zero fałszywych trafień w drugą stronę: każdy węzeł z literałem zgodnym z rozwiązaną wartością renderował się poprawnie. Objaw zgłosił właściciel jako „wyblakłe pastylki w trybie ciemnym"; 20 z 44 siedziało jednak w trybie **jasnym**, gdzie różnica jest optycznie niewidoczna, więc zgłoszenie zaniżało zasięg. Diagnostyka sprawdzająca powiązanie, obrys, krycie paintu i krycie węzła orzekła „nic nie jest zepsute" — bo żadna z tych czterech rzeczy zepsuta nie była. **Nie zakładaj, że powiązanie wygrywa z literałem.**

**Why:** żaden audyt sprawdzający tylko obecność wiązania tego nie złapie. Wada jest w wartości, którą sam wpisałeś jako „nieużywaną" bazę.

**How to apply:**

1. Rozwiąż wartość zmiennej dla trybu przypiętego na wariancie (`node.explicitVariableModes[collectionId]`), idąc po aliasach aż do prymitywu.
2. Zbuduj paint z **tą** wartością jako bazą, dopiero potem zwiąż zmienną. Przy alfie < 1 ustaw `opacity` na paincie, nie w kolorze.
3. Do odcisku strukturalnego dołóż kontrolę: dla każdego związanego paintu porównaj `hex(paint.color)` z wartością zmiennej rozwiązaną w trybie wariantu. Rozjazd = zamrożony fallback. Ta kontrola wyłapała jedną gałkę, która przeżyła całą naprawę zbiorczą.

**Pomiar 2026-09-10 (kadrownik logo) — dwie rzeczy naraz.**

1. **`figma.variables.resolveForConsumer` NIE ISTNIEJE w tym buildzie API** (`TypeError: not a
   function`). Owinalem je w `try/catch`, wiec wyjatek lecial przy KAZDYM wezle, `resolved`
   zostawalo `null`, a petla robila `continue` — bramka orzekla „84 painty sprawdzone, zero
   zamrozonych fallbackow", nie sprawdziwszy ani jednego. Zlapalem to dopiero pytaniem
   kontrolnym: zasialem Light i Dark TYM SAMYM literalem, wiec „zero rozjazdow" bylo
   arytmetycznie niemozliwe. **Nigdy nie owijaj rozwiazywania zmiennej w cichy `catch`** —
   brak wartosci musi byc ZGLOSZONYM wpisem, nie pominietym wezlem.
2. Wlasny resolver dziala: idz w gore po `explicitVariableModes`, **zatrzymujac sie na PAGE**
   (na DOCUMENT getter rzuca), potem `valuesByMode[modeId]` i rekurencja po `VARIABLE_ALIAS`.
3. **W tym buildzie `setBoundVariableForPaint` SAM rozwiazuje literal** do wartosci zmiennej w
   trybie wezla. Zmierzone na 84 paintach: zasiane przyblizenia zostaly nadpisane — Light dostal
   `#fef2f2` alfa 1, Dark `#ef4444` alfa 0,16, mimo ze oba zasialem tym samym `{1,.95,.95}`.
   Nie znaczy to, ze pulapka znikla — znaczy, ze **kontrola jest tania i trzeba ja robic**,
   bo tylko ona odroznia „zasialem dobrze" od „API mnie uratowalo".

Odcisk i zrzut sprawdzają rozłączne rzeczy — patrz [[figma-odcisk-musi-czytac-wagi-obrysu]] i [[figma-render-nie-jest-dowodem]]. Podobnie po cichu przepada krycie paintu — patrz [[figma-paint-opacity-silently-dropped]].
