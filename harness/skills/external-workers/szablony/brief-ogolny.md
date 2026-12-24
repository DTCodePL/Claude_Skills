# Szablon: ogólny brief wykonawcy (FE/BE, Muse / Codex)

Worker nie widzi rozmowy ani ustaleń — brief zawiera **wszystko**. Sekcja „Obowiązujące
reguły projektu”: dla Codexa zawsze wklejone sekcje `AGENTS.md` dotyczące zadania; dla
Muse wystarczą nazwy sekcji (`--trust-workspace` ładuje plik sam); dla Gemini brief każe
przeczytać `AGENTS.md` ścieżką bezwzględną (`..\gemini.md`). Dwa ostatnie punkty nie są
ozdobnikiem — wykonawcy wielokrotnie obalali przesłanki briefu i **za każdym razem mieli
rację**. Brief piszący pliki niezmiennika dostaje klauzulę stopu bez progu (globalny
`CLAUDE.md`, „Kontrakt briefu”).

~~~markdown
## Kontekst
<repo, ścieżki, stan wyjściowy — konkretnie, bez odsyłania do rozmowy>

## Specyfikacja
<DECYZJE, nie cele. Nazwy plików, klas, tokenów, sygnatury, przypadki brzegowe.>

## Obowiązujące reguły projektu
<wklejone sekcje AGENTS.md, które dotyczą tego zadania — dla Codexa zawsze;
dla Sparka wystarczą nazwy sekcji, bo --trust-workspace ładuje plik sam>

## Definicja ukończenia
<co ma powstać i jak to zweryfikuję>
<FE ze zmianą kodu aplikacji — zawsze także: `npx --no-install ngc -p tsconfig.app.json --noEmit`;
błąd w pliku spoza briefu zgłoś z `plik:linia`, nie poprawiaj>

Jeśli błędne założenie, sprzeczność albo luka zmienia wynik (zachowanie, dane,
bezpieczeństwo, kontrakt, tekst dla użytkownika albo listę plików), ZATRZYMAJ SIĘ
i zgłoś to. Drobną nieścisłość, dla której repozytorium pokazuje jedną poprawną
wartość (numer linii, literówka, przeniesiony plik), popraw, pracuj dalej i opisz
w raporcie.

## Wymagana sekcja raportu
Co uważasz za błędne w tej specyfikacji?
~~~
