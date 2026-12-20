# Krok 1 — Zidentyfikuj projekt QA Sphere odpowiadający repo

Skill działa w różnych repo, więc najpierw ustal właściwy projekt — **nie zgaduj, potwierdź**.

1. Ustal tożsamość repo:
   ```bash
   git remote get-url origin
   basename "$(git rev-parse --show-toplevel)"
   ```
2. `list_projects` (bez filtra `archived`, żeby widzieć także zarchiwizowane — zapis do zarchiwizowanego projektu pada). Zwraca `projects[]` z `code`, `title`, `archivedAt?` oraz `links[]` — pole **bywa nieobecne** (ZEB go nie ma), więc traktuj je jako sygnał dodatkowy, nie wymagany.
3. Dopasuj projekt do repo w tej kolejności pewności:
   - **a)** któryś z `links[].url` projektu zawiera URL remote'a repo (host + ścieżka org/repo) → najmocniejszy sygnał;
   - **b)** `code` lub `title` projektu odpowiada nazwie repo / produktu (repo `ZebraniFE`/`ZebraniBE` → `Zebrani.pl` (`ZEB`); `tachoping*` → TachoPing; `ustawozerca*` → Ustawożerca);
   - **c)** brak jednoznacznego trafienia → **pokaż userowi listę projektów (code + title) i zapytaj, do którego wrzucić**. Nie twórz niczego bez potwierdzenia.
4. Zapamiętaj `PROJECT` = `code` wybranego projektu. Każde kolejne narzędzie przyjmuje go jako `projectCode`.

> Jeśli user wprost poda projekt — użyj go, ale potwierdź `get_project(projectCode)`, że istnieje i nie ma `archivedAt`.
