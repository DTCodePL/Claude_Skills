---
name: zebrani-pakiet-dostawcy-w-paczce-design-systemu
description: "Pakiet znaków dostawcy wrzucony do „Zebrani.pl Design System/” wywala test lustra (design-system-mirror.spec) — także nietrackowany i sam ZIP; przycinaj, mirroruj do skillu, dopisz wyjątek koloru, npm run ds:zip"
metadata: 
  node_type: memory
  type: project
  originSessionId: 5ef8db94-c7d7-43ef-bd3f-9e71b86df100
  modified: 2026-09-21T13:10:59.128Z
---

Katalog `Dokumentacja/Zebrani/Zebrani.pl Design System/` jest **paczką lustrzaną**: test
`src/app/theme/design-system-mirror.spec.ts` w ZebraniFE porównuje CAŁY zestaw plików na dysku
(`packageFilePaths`, także nietrackowane w git i luźne `.zip`) z kopią w skillu
`~/.claude/skills/zebrani-design/` i sprawdza, że każdy HEX w paczce jest tokenem
(`COLOR_AUTHORITY_EXCEPTIONS` zwalnia tylko wypisane katalogi). Archiwum
`Zebrani.pl Design System.zip` musi znać nowy zestaw — `npm run ds:zip` (kod 1 przy pierwszym
uruchomieniu = przebudowano, drugie = 0).

Zmierzone 2026-09-21 (PBI #2171): rozpakowany pakiet Apple „Add to Apple Wallet Badges” (418 plików,
`__MACOSX/`, `.DS_Store`, `.webloc`, 45 lokalizacji) plus 56 MB `Add-to-Apple-Wallet.zip` obok
dały 2 czerwone testy jeszcze przed dotknięciem kodu. Wzorzec z Google (`add-to-wallet-svg/`,
tylko 4 pliki pl/enGB, w obu kopiach, na liście wyjątków) — decyzja Damiana: **tak samo dla Apple**
(`Add-to-Apple-Wallet/` przycięty do `PL/` i `US_UK/`, kopia w skillu, wyjątek z uzasadnieniem
„ta sama klasa: znak dostawcy”).

**Why:** test czyta dysk, nie git — plik „tylko u mnie lokalnie” psuje `npm test` tak samo jak
scommitowany, a komunikat wskazuje na paczkę, nie na przyczynę (cudzy ZIP obok).

**How to apply:** zanim wrzucisz cokolwiek do katalogu paczki, zdecyduj: przyciąć do potrzebnych
lokalizacji, usunąć śmieci archiwum, skopiować do skillu, dopisać do `COLOR_AUTHORITY_EXCEPTIONS`
z uzasadnieniem klasy (nie „bo test krzyczy”), `npm run ds:zip`, zatwierdzić nowy ZIP paczki.
Pobrany ZIP źródłowy trzymaj poza katalogiem paczki. Powiązane:
[[zebrani-instrukcje-to-dwie-osobne-kopie]], [[skill-tokens-are-stale]].
