---
name: qasphere-test-generator
description: Używaj na „pokryj testami", „wrzuć testy do QA Sphere" i prośby o test case'y z wykonanej pracy. Generuje zestaw przypadków testowych QA Sphere dla ukończonego zadania: przegląda istniejące test case'y w obszarze zmiany i dopisuje brakujące, po polsku, jako standalone.
user-invocable: true
version: loader
mode: remote-loader
remote:
  github_raw: "https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/QA%20Sphere%20%E2%80%94%20Test%20Generator/SKILL.md"
  github_page: "https://github.com/DTCodePL/Claude_Skills/blob/main/QA%20Sphere%20%E2%80%94%20Test%20Generator/SKILL.md"
---

# QA Sphere — Test Generator (loader)

Ten plik jest **cienkim loaderem**. Nie zawiera logiki generowania testów ani endpointów —
pełna, zawsze aktualna i **wersjonowana** wersja jest trzymana na GitHubie i to ona jest źródłem prawdy.

## Krok obowiązkowy — pobierz i zastosuj wersję z GitHuba

Zanim wygenerujesz lub utworzysz jakikolwiek test case w QA Sphere:

**1. Pobierz pełny skill przez bash_tool:**
```bash
curl -fsSL "https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/QA%20Sphere%20%E2%80%94%20Test%20Generator/SKILL.md" \
  -o /tmp/qasphere_test_generator_skill.md
cat /tmp/qasphere_test_generator_skill.md
```

**2. Zastosuj pobraną treść ściśle.** `SKILL.md` to rdzeń: twarde zasady, przebieg krok po kroku i odsyłacze do plików `reference/*.md`. Każdy wskazany plik pobierz przed krokiem, który go wymaga:
```bash
curl -fsSL "https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/QA%20Sphere%20%E2%80%94%20Test%20Generator/reference/<plik>.md"
```
Szczegóły (mapowanie repo→projekt, zasady przypadków, format treści, transport REST, `qas.py`) są tylko w tych plikach.

**3. Obsługa błędu pobierania** — jeśli `curl` zwróci błąd, plik jest pusty lub niedostępny:
- poinformuj użytkownika, że nie udało się pobrać aktualnej wersji z GitHuba,
- **zatrzymaj się i zapytaj, czy kontynuować** — nie zgaduj logiki, endpointów ani struktury z pamięci.

> ⚠️ Nie utrzymuj logiki w tym pliku i nie próbuj „aktualizować" go lokalnie.
> Wszystkie zmiany rób w repozytorium na GitHubie (z podbiciem `version:`) —
> loader zawsze pobierze najnowszą wersję.
