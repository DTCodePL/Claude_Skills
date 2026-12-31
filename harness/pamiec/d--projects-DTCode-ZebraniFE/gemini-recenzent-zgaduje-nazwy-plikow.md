---
name: gemini-recenzent-zgaduje-nazwy-plikow
description: "Gemini -Access read zgaduje ścieżki Angulara z przyrostkiem .component, po chybieniu sięga po powłokę i kończy turę pustą odpowiedzią — brief recenzji musi podać dokładne ścieżki i zakaz poleceń"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-11-10T13:28:42.574Z
---

Zmierzone 2026-09-26 (Feature 1755, recenzja `ThemeMode`): brief recenzji mówił „czytaj konsumentów
`src/app/shared/theme/theme-toggle-button/`”. Gemini (`-Access read`) zgadł nazwę
`theme-toggle-button.component.ts` (domyślna konwencja Angular CLI — w Zebrani pliki są BEZ przyrostka),
dostał „file not found”, sięgnął po `Get-ChildItem` → polecenie odrzucone → tura zakończona pustą
odpowiedzią, wrapper `status=failed`, exit 3 (32 s, zero raportu).

**Why:** w trybie odczytu Gemini ma tylko `read_file`/`read_url` i 3 narzędzia Angular MCP; każde
odrzucone narzędzie zeruje całą turę (to samo, co przy researchu). Katalog zamiast pliku zaprasza do
listowania.

**How to apply:** w briefie recenzji dla Gemini:
- wypisz DOKŁADNE ścieżki plików do przeczytania (ukośniki `/`, bez katalogów „do przejrzenia”);
- dopisz wprost: „Nie uruchamiaj ŻADNYCH poleceń powłoki — odrzucone narzędzie kończy turę pustą
  odpowiedzią; nazwy plików nie mają przyrostka `.component`”;
- ścieżki wklejane przez Pythona pisz z `/` albo jako surowy tekst — `\t`/`\a` w zwykłym literale
  Pythona zamieniły ścieżki Windows w tabulatory i dzwonki (ten sam dzień).

Nawrót 2026-10-26 (Bug #2840, R2-FE): brief miał zakaz „nie uruchamiaj poleceń”, ale bez podanego skutku, a w kontekście wymieniał katalog (`src/app/core/errors/`). Po 36 krokach Gemini sięgnął po `rg "deactivatedAt"` (szukał symbolu, nie pliku). Wynik: pusta tura, exit 3, 142 s. Sam zakaz nie wystarcza. Brief potrzebuje trzech rzeczy:
- pełnej listy plików kontekstu;
- skutku odrzucenia („raport przepada”);
- wskazówki „szukasz symbolu? czytaj pliki z listy”.

Nawrót 2026-11-10 (PBI #2933, R1): brief podał obrazy wzorcem `figma\*.png` i katalog `overlay-panel/`. Gemini zgadywał nazwy PNG (`skan-desktop.png`, `ScanCard.png`…), czytał `.git/logs/HEAD`, a na końcu sięgnął po `/home/gemini2/.bash_history` (poza `D:\projects\DTCode`). Odmowa wyzerowała turę: exit 3 po 396 s i ~5 mln tokenów cache, raport pusty. **Globy (`*.png`) to też katalog** — każdy obraz i plik kontekstu podawaj pełną ścieżką.

Pokrewne: [[powershell-start-job-ginie-z-sesja-narzedzia]], [[bash-heredoc-zjada-odwrotne-ukosniki]].

Nawrót 2026-12-21 (Bugi #3826/#3851, recenzja pliku podglądu QA Sphere, Neon `medium` A): brief recenzji pliku QAS nie miał zakazu poleceń, bo szablon recenzji kodu go nie obejmował. Gemini sięgnął po `python`, pusta tura, exit 3 po 26 s. Zakaz poleceń ze skutkiem należy do **każdego** briefu Gemini `-Access read`, także recenzji dokumentów i plików QAS.
