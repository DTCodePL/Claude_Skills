# Zasady jakości (twardo)

- Język **polski**, zawsze — **z diakrytykami** (pomiar 2026-09-22: MCP i REST trzymają UTF-8; dawna reguła „ASCII-only" nie obowiązuje).
- Każdy test case **samowystarczalny** — wykona go ktoś, kto pierwszy raz widzi aplikację.
- Dane wej/wyj **konkretne**, nie placeholdery.
- **Nie twórz** niczego przed potwierdzeniem projektu (Krok 1) i akceptacją pliku podglądu (Krok 5).
- Dąż do **pełnego pokrycia** — przejdź każdą kategorię z Kroku 2 i jawnie zaznacz pominięcia.
- **Najpierw przegląd, potem nowe** (Krok 2b): każdy przypadek z zakresu przeglądu ma werdykt `keep` / `update` /
  `retire`; nowe przypadki pokrywają tylko luki. Nic nie dostaje `[Removed]` bez akceptacji pliku podglądu, a `[Removed]`
  to oznaczenie (tag i prefiks tytułu), nie usunięcie — API nie przenosi ani nie usuwa; usuwa człowiek w UI.
- Nowe foldery **zawsze** pod folderem-korzeniem projektu — `path` zaczyna się od tytułu `ROOT`.
- **Nic „na próbę".** Delete nie istnieje — każdy test case utworzony „żeby sprawdzić" zostaje w rejestrze. Eksperymenty z formatem rób na **istniejącym** przypadku przez `update_test_case`: najpierw `get_test_case(richTextFormat: "html")` i zapis oryginału, potem próba, potem przywrócenie z pełną listą kroków i odczyt kontrolny.
- `list_custom_fields` **przed** `create_test_case`; wartość dropdownu to string opcji, nie `id`.
- **AI-wykrywanie duplikatów w UI jest niedostępne powyżej 500 test case'ów** — w takich projektach kontrola z 4a.3 jest jedyna.
- **Skrypt SQL domyślnie jako tekst kroku** (`data` z `format: "sql"`), plik dopiero gdy skrypt jest długi — i wgrywany po akceptacji podglądu, bo pliku też się nie kasuje (4d).
- Format treści wynika z transportu (Krok 0): MCP → Markdown, REST → HTML. Bez konwersji w locie.
