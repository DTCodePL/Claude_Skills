# Szablon: recenzja diffu przez Muse (`-Access read`)

Użycie: `-Engine spark -Access read -Repo <repo> -Effort <z briefu>`; diff dostarcza
architekt (`git diff HEAD -- <pliki>` wklejony poniżej plus lista nowych plików do
przeczytania). Mechanika i warunki: `..\muse.md`, sekcja „Recenzja przez Muse”.
Po przebiegu `git status` w repo — recenzja niczego nie zmienia.

~~~markdown
## Kontekst
Repozytorium <nazwa>. Recenzujesz niescommitowane zmiany etapu <nazwa etapu>;
kod napisał inny wykonawca.

## Zakres
Pliki: <lista>. Diff plików śledzonych:
```diff
<wynik git diff HEAD -- pliki>
```
Nowe pliki — przeczytaj w całości: <lista ścieżek>.

## Zadanie
Znajdź defekty: błędy logiki, wyścigi, przypadki brzegowe, obsługę błędów,
łamanie reguł z `AGENTS.md`. Czytaj dowolne pliki repozytorium dla kontekstu.
**Nie modyfikuj żadnych plików; nie uruchamiaj git, npm ani dotnet.** Nie
zgłaszaj stylu, którego pilnują lint i formatter.

## Format wyniku
Każde znalezisko: `[P0–P3] tytuł`, `plik:linia` z dosłownym cytatem linii,
scenariusz (konkretne wejście → zły wynik; przy P0/P1 sprawdzony przed
zgłoszeniem), dlaczego to defekt, proponowana poprawka. Na końcu werdykt
(poprawny / niepoprawny) z pewnością 0–1. Cały raport wypisz na stdout jako
ostatnią rzecz przebiegu.

Błędne założenie tego briefu zgłoś jako znalezisko i sprawdzaj dalej pozostałe
punkty. ZATRZYMAJ SIĘ tylko wtedy, gdy pracy nie da się wykonać.

## Wymagana sekcja raportu
Co uważasz za błędne w tym briefie?
~~~
