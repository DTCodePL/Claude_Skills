# Szablon: recenzja albo research przez Gemini (konto A — ma WWW)

Użycie: `-Engine gemini -Access read`. Część „Zadanie (recenzja)” działa na obu kontach
(A i B; na B bez WWW i bez listowania katalogów, więc podaj dokładne ścieżki plików).
Część „Zadanie (research)” — **zamiast** recenzji — tylko dla konta A, które ma
wyszukiwanie i pobieranie stron; samo `-Access read` z Helium trafia na B, więc research
wymaga modelu tylko-A (`gemini-4-neon-*`) albo `-GeminiHost windows -GeminiPowod "<powód>"`;
**dla konta B użyj `research-gemini-b.md`**. Ścieżki
bezwzględne w backtickach, jedna na pozycję listy (konto B tłumaczy je na `/mnt/d/…`).

~~~markdown
## Kontekst
Repozytorium: `D:\projects\DTCode\<repo>`
Zanim zaczniesz, przeczytaj wiążące reguły projektu:
- `D:\projects\DTCode\<repo>\AGENTS.md`
Narzędziom plikowym podawaj WYŁĄCZNIE ścieżki bezwzględne.
Nie uruchamiaj żadnych poleceń powłoki i nie zapisuj plików — takie próby są
automatycznie odrzucane i przerywają pracę.

## Zadanie (recenzja)
Recenzujesz niescommitowane zmiany etapu <nazwa>; kod napisał inny wykonawca.
Pliki (jedna ścieżka bezwzględna w backtickach na pozycję):
- `<ścieżka>`

Diff:
```diff
<git diff HEAD -- pliki>
```
Znajdź defekty poprawności: logika, wyścigi, przypadki brzegowe, obsługa
błędów, łamanie reguł z AGENTS.md. Nie zgłaszaj stylu pilnowanego przez lint.

## Zadanie (research) — zamiast powyższego
<pytanie>. Używaj wyłącznie wyszukiwania i pobierania stron. Przy każdym
twierdzeniu podaj adres źródła; stronę uciętą albo niedostępną zgłoś wprost.

## Format wyniku
Recenzja: `[P0–P3] tytuł`, `ścieżka:linia` z dosłownym cytatem linii,
scenariusz (wejście → zły wynik; przy P0/P1 sprawdzony przed zgłoszeniem),
dlaczego to defekt, poprawka; na końcu werdykt z pewnością 0–1.

Błędne założenie tego briefu zgłoś jako znalezisko i sprawdzaj dalej pozostałe
punkty. ZATRZYMAJ SIĘ tylko wtedy, gdy pracy nie da się wykonać.

## Wymagana sekcja raportu
Co uważasz za błędne w tym briefie?
~~~
