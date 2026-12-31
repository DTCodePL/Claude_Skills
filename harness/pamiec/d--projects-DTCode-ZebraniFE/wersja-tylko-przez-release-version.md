---
name: wersja-tylko-przez-release-version
description: Numer wersji Zebranych podnosi skrypt release_version.py, nie ręczna edycja; aplikacja czyta version.json
metadata:
  type: feedback
---

Wersję FE/BE Zebranych podnoś skryptem `D:/projects/DTCode/Claude_Skills/Implement ADO Feature – Zebrani/scripts/release_version.py --repo <repo> --work-item <PBI> --bump minor|patch --write`, nigdy ręcznie.

**Why:** 31.12.2026 (#4216) podniosłem ręcznie tylko `package.json` i `package-lock.json`. Aplikacja, `/version.json` i pasek „FE x.y.z” czytają `version.json`, więc na pre-prod nowy kod przedstawiał się jako 1.50.0 i trzeba było wdrażać drugi raz. Testy, lint i build tego nie wykrywają.

**How to apply:** przed pushem uruchom skrypt i sprawdź `git grep "<stara wersja>"`; po wdrożeniu odczytaj `https://pre.zebrani.pl/version.json` i porównaj numer oraz `commitSha`. Wdrożenie: `gh workflow run deploy-preprod.yml --ref main -f runner=local` (domyślny runner to płatny `github`), zob. [[ci-self-hosted-runner-wsl]].
