# Szablon: brief wykonawcy Gemini (`-Access write`, konto A)

Użycie: `-Engine gemini -Access write -Model gemini-4-neon-<effort>` (albo inny model
zapisu wskazany w briefie), `-Repo` = repozytorium. Nigdy dla briefów wysokiej stawki.
Brief zawsze każe przeczytać `AGENTS.md` ścieżką bezwzględną (automatycznie wczytany
początek jest ucięty po ok. 24 000 B — `..\gemini.md`). Ścieżki w briefie wyłącznie
bezwzględne. Zakres plików rozłączny z innymi briefami fali.

~~~markdown
## Kontekst
JESTEŚ WYKONAWCĄ. Repozytorium: D:\projects\DTCode\<repo>. Zanim zaczniesz,
przeczytaj D:\projects\DTCode\<repo>\AGENTS.md — to wiążące reguły projektu.
Narzędziom plikowym podawaj WYŁĄCZNIE ścieżki bezwzględne.
Równolegle pracują inni wykonawcy na innych plikach — zmieniasz wyłącznie
pliki z sekcji „Zakres”.

## Zakres
<lista plików bezwzględnych — rozłączna z innymi briefami fali>

## Specyfikacja
<decyzje, nie cele>

## Sprawdzenia (tylko własne pliki)
`npx --no-install eslint <pliki>`, `npx --no-install prettier --check <pliki>`,
`npx --no-install ng test --include <spec>`; gdy zmieniasz kod aplikacji FE, także
`npx --no-install ngc -p tsconfig.app.json --noEmit` (błąd w pliku
spoza briefu zgłoś z `plik:linia`, nie poprawiaj). NIGDY `npm run lint:fix`, `npm run format`,
`npm run build` ani `npm install` — przepisują całe repo albo zależności;
pełną walidację robi architekt. Git tylko do odczytu (`status`, `diff`).

## Definicja ukończenia
<co ma powstać>; sprawdzenia z listy przechodzą; raport z wynikami poleceń.

Jeśli błędne założenie, sprzeczność albo luka zmienia wynik (zachowanie, dane,
bezpieczeństwo, kontrakt, tekst dla użytkownika albo listę plików), ZATRZYMAJ SIĘ
i zgłoś to. Drobną nieścisłość, dla której repozytorium pokazuje jedną poprawną
wartość (numer linii, literówka, przeniesiony plik), popraw, pracuj dalej i opisz
w raporcie.

## Wymagana sekcja raportu
Co uważasz za błędne w tej specyfikacji?
~~~
