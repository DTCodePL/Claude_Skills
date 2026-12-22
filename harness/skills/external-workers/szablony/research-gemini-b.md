# Szablon: research przez Gemini na koncie B (bez WWW)

Użycie: `-Engine gemini -Access read -GeminiHost wsl -Repo D:\projects\DTCode\<repo>`
(albo bez `-GeminiHost` — dla odczytu modelem z B, np. Helium, wrapper wybierze `wsl`
sam). Dla konta A, które ma WWW, jest `recenzja-research-gemini-a.md`.

**Dlaczego inny szablon.** Konto B nie ma WWW (2026-12-16): w trybie bez okna model nie
dostaje narzędzia do pobierania stron, a `search_web` jest odrzucane (pusta tura,
exit 3, albo STOP z raportem). Strony pobiera **Claude** (właściciel, 2026-12-17) do
`D:\projects\DTCode\_robocze\<zadanie>\` jako tekst, a worker czyta te pliki. Dlatego
brief nie każe „szukać w sieci”, tylko podaje **dokładne ścieżki plików** i **adresy
oryginałów** do cytowania.

Przed uruchomieniem (po stronie Claude'a):

1. Pobierz każdą potrzebną stronę i zapisz ją jako osobny plik tekstowy w
   `D:\projects\DTCode\_robocze\<zadanie>\` (np. `zrodlo-1.md`, `zrodlo-2.md`).
   Nigdy nowy folder w korzeniu `D:\projects\DTCode`.
2. Zanotuj adres oryginału każdego pliku i wpisz go przy pliku w sekcji „Źródła” briefu.
3. Ścieżki wpisuj w backtickach, jedna na pozycję listy, bez tekstu w nawiasie za
   ścieżką (wrapper tłumaczy je na `/mnt/d/…` i inaczej odmówi).
4. Jeśli strona była ucięta albo pobranie się nie udało, zaznacz to w sekcji „Źródła” — worker
   ma to zgłosić, nie zgadywać.

~~~markdown
## Kontekst
Repozytorium: `D:\projects\DTCode\<repo>`
Zanim zaczniesz, przeczytaj wiążące reguły projektu:
- `D:\projects\DTCode\<repo>\AGENTS.md`
Narzędziom plikowym podawaj WYŁĄCZNIE ścieżki bezwzględne.
Nie masz dostępu do WWW: nie próbuj wyszukiwać ani pobierać stron (takie próby są
odrzucane i przerywają pracę). Nie uruchamiaj poleceń powłoki i nie zapisuj plików.

## Źródła (pliki tekstowe pobrane przez zlecającego)
Czytaj w całości, tylko te pliki:
- `D:\projects\DTCode\_robocze\<zadanie>\zrodlo-1.md` — oryginał: <adres URL 1>
- `D:\projects\DTCode\_robocze\<zadanie>\zrodlo-2.md` — oryginał: <adres URL 2>
(Plik ucięty albo niepełny: <lista, jeśli dotyczy>.)

## Zadanie (research)
<pytanie>. Opieraj się wyłącznie na plikach z sekcji „Źródła” (i na repozytorium, jeśli
pytanie go dotyczy). Przy każdym twierdzeniu podaj adres oryginału źródła (URL z
sekcji „Źródła”, nie ścieżkę pliku) i krótki dosłowny cytat. Plik ucięty, niepełny albo
niewystarczający do odpowiedzi zgłoś wprost. Czego pliki nie rozstrzygają, oznacz
„brak w źródłach”; nie uzupełniaj z własnej wiedzy bez wyraźnego oznaczenia.

## Format wyniku
Lista twierdzeń: twierdzenie, adres oryginału, cytat; na końcu sekcja „Luki i
niepewności” oraz ocena pewności 0–1.

Błędne założenie tego briefu zgłoś jako znalezisko i sprawdzaj dalej pozostałe
punkty. ZATRZYMAJ SIĘ tylko wtedy, gdy pracy nie da się wykonać.

## Wymagana sekcja raportu
Co uważasz za błędne w tym briefie?
~~~
