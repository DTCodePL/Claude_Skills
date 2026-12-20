---
name: sekrety-github-przenosi-tylko-przebieg
description: Sekretów GitHuba nie da się odczytać ani skopiować z API — przenosi je tylko przebieg workflow; weryfikacja skrótem nie odróżnia sekretu środowiska od fallbacku na repo
metadata:
  node_type: memory
  type: reference
  originSessionId: fbb39764-41fd-4905-a88e-a445468416d0
  modified: 2026-09-26T17:14:24.954Z
---

Sekrety GitHub Actions są tylko do zapisu — API ani `gh` nie oddają wartości, a środowiska nie da
się przemianować. Przeniesienie repo → środowisko (PBI #2365, 2026-09-26) zrobione jednorazowym
workflowem na gałęzi `ops/…` z wyzwalaczem `push` (bez commitu na `main`; plik dodany Contents API):
job bez `environment:` czyta `secrets.X` i robi `printf '%s' "$v" | gh secret set X --env PreProd`,
z `GH_TOKEN` = tymczasowy sekret repo z `gh auth token` (GITHUB_TOKEN nie ma uprawnienia do sekretów).
Drugi job z `environment: PreProd` porównuje skróty `sha256(run_id:wartość)` z outputu pierwszego.

**Pułapka weryfikacji:** dopóki sekret istnieje też na poziomie repo, job w środowisku przy BRAKU
sekretu środowiska dostaje wartość repo — skróty zgodzą się fałszywie. Obecność potwierdza tylko
lista `GET environments/<env>/secrets`; skrót dowodzi wyłącznie równości wartości.

Po przebiegu sprzątnij: sekret z tokenem, gałąź, przebieg (`gh run delete`) i wpis wdrożenia,
który drugi job zostawia w środowisku (status `inactive`, potem `DELETE deployments/<id>`).
Stan docelowy Zebrani: [[zebrani-srodowisko-produkcyjne-mikrus]] — `Prod` pusty, deploy tylko z `main`.
