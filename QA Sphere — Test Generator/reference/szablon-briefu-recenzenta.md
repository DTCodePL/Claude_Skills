# Szablon briefu recenzenta (`-Access read`)

~~~markdown
## Kontekst
Recenzujesz plik manualnych przypadków testowych QA Sphere, który napisał inny wykonawca: <plik>.
Specyfikacja: <ścieżka SKILL.md> i wskazane w nim pliki `reference/` (Kroki 2–4c). Kod i dokumentacja do sprawdzania faktów: <ścieżki>.
Nie zapisuj plików i nie uruchamiaj poleceń.

## Zadanie
Znajdź: (1) fakty niezgodne z kodem — komunikat inny niż w `pl.json`, zła trasa, konto, hasło lub dane spoza
seedów, krok niewykonalny; (2) luki pokrycia wobec kategorii Kroku 2 i kryteriów work itemu; (3) przypadki, które
obchodzą znany defekt, zamiast go wykazać; (4) przypadki niesamowystarczalne; (5) werdykty przeglądu istniejących
(Krok 2b, treść w `existing[]` pliku <katalog>/context.json): `keep` dla przypadku, który przeczy kodowi albo
dokumentacji; `update`, który zmienia cel testu (powinien być `retire` + nowy); `retire` bez uzasadnienia, wbrew
Krokowi 2b albo zabierający pokrycie, którego nic nie zastępuje. Kształtu i Markdown nie zgłaszaj — pilnuje ich
`qas.py lint`.

## Format wyniku
`[P0–P3] <klucz> — tytuł`, pole, dowód (`ścieżka:linia` albo cytat), poprawka. Każde P0/P1 sprawdź konkretnym
scenariuszem, zanim je zgłosisz; zachowanie sprzed zmiany nie jest defektem pliku.

Błędne założenie tego briefu zgłoś jako znalezisko i sprawdzaj dalej pozostałe
punkty. ZATRZYMAJ SIĘ tylko wtedy, gdy pracy nie da się wykonać.

## Wymagana sekcja raportu
Co uważasz za błędne w tym briefie?
~~~
