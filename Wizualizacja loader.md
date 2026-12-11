---
name: wizualizacja
description: >
  Wizualizacja (makieta) strony internetowej dla klienta DTCode. Wyzwalacze:
  „/wizualizacja”, „zrób wizualizację / makietę strony dla…”, „przygotuj projekt
  strony dla klienta”, „pokaż, jak mogłaby wyglądać ich strona”, a także powrót
  do zaczętej wizualizacji: wklejony wybór kierunków (np. „1A 2C 3B”), „złóż
  gotową stronę”. UŻYWAJ ZAWSZE, gdy user podaje firmę albo adres strony i chce
  zobaczyć nowy wygląd — nawet jeśli nie padnie słowo „skill”. Nie dotyczy
  ekranów własnych aplikacji DTCode (Zebrani, MPLRT, TachoPing).
argument-hint: '<firma, adres strony, wszystko, co wiesz o kliencie>'
user-invocable: true
version: loader
language: pl
organization: DTCode
mode: remote-loader
remote:
  github_raw: 'https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/wizualizacja/SKILL.md'
  github_page: 'https://github.com/DTCodePL/Claude_Skills/blob/main/wizualizacja/SKILL.md'
---

# Wizualizacja strony klienta (loader)

Ten plik jest **cienkim loaderem**. Nie zawiera logiki zadania — pełna, zawsze
aktualna i **wersjonowana** wersja skilla jest trzymana na GitHubie i to ona jest
źródłem prawdy.

Dane klienta od właściciela: $ARGUMENTS

## Krok obowiązkowy — pobierz i zastosuj wersję z GitHuba

Zanim odpowiesz właścicielowi, zadasz pytanie albo zaczniesz projektować:

**1. Pobierz pełny skill przez bash_tool (albo PowerShell — patrz niżej):**

```bash
curl -fsSL "https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/wizualizacja/SKILL.md" \
  -o /tmp/wizualizacja_skill.md
cat /tmp/wizualizacja_skill.md
```

PowerShell:

```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/wizualizacja/SKILL.md" `
  -OutFile "$env:TEMP\wizualizacja_skill.md"
Get-Content "$env:TEMP\wizualizacja_skill.md" -Encoding utf8
```

**2. Wykonaj zadanie ściśle według pobranej treści** — to ona mówi, skąd wziąć
zasady i szablon, o co wolno zapytać, gdzie zapisać pliki i kiedy czekać na wybór
właściciela.

**3. Obsługa błędu pobierania** — jeśli `curl`/`Invoke-WebRequest` zwróci 404,
nie ma sieci albo plik jest pusty/niepoprawny:

- poinformuj użytkownika, że nie udało się pobrać aktualnej wersji z GitHuba,
- **zatrzymaj się i zapytaj, czy kontynuować** — nie zgaduj przebiegu z pamięci.

> ⚠️ Nie utrzymuj logiki zadania w tym pliku i nie próbuj go „aktualizować”
> lokalnie. Wszystkie zmiany w skillu robi się w repozytorium na GitHubie —
> loader zawsze pobierze najnowszą wersję. Wzorzec:
> `Claude_Skills/Wizualizacja loader.md`; kopia w `~/.claude/skills/wizualizacja/SKILL.md`
> jest z nim identyczna bajt w bajt.
