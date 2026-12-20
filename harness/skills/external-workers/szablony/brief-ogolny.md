# Szablon: ogólny brief wykonawcy (FE/BE, Muse / Codex)

Worker nie widzi rozmowy ani ustaleń — brief zawiera **wszystko**. Sekcja „Obowiązujące
reguły projektu”: dla Codexa zawsze wklejone sekcje `AGENTS.md` dotyczące zadania; dla
Muse wystarczą nazwy sekcji (`--trust-workspace` ładuje plik sam); dla Gemini brief każe
przeczytać `AGENTS.md` ścieżką bezwzględną (`..\gemini.md`). Dwa ostatnie punkty nie są
ozdobnikiem — wykonawcy wielokrotnie obalali przesłanki briefu i **za każdym razem mieli
rację**.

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

Jeśli któreś założenie tej specyfikacji jest błędne, ZATRZYMAJ SIĘ i zgłoś to,
zamiast wykonywać ją dosłownie.

## Wymagana sekcja raportu
Co uważasz za błędne w tej specyfikacji?
~~~
