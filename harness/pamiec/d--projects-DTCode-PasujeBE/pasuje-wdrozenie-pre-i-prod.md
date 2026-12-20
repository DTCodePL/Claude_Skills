---
name: pasuje-wdrozenie-pre-i-prod
description: "pasu.je — każdą odebraną zmianę wdrażaj od razu na PreProd i Prod; Prod nie czeka na oględziny PreProd"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-22T23:40:31.386Z
---

Każda odebrana zmiana pasu.je (FE i BE) idzie od razu na oba środowiska: `gh workflow run deploy.yml -f environment=PreProd+Prod -f runner=local`. Nie zatrzymuj Prod na PreProd, żeby najpierw oglądać zrzuty albo porównywać wygląd — oględziny i poprawki robisz już na Prod. Nie pytaj o zgodę.

**Why:** właściciel (2026-11-20): „Wszystko wdrażamy nie tylko na preprod, ale też na prod.” Ponownie 2026-11-23, gdy wstrzymałem Prod przebudowy AmmoBox do porównania zrzutów: „wrzucaj od razu na proda”, „prod i tak jeszcze nie ma klientow” (chodzi o AmmoBox; sklep korków na tym samym froncie ma klientów).

**How to apply:** po walidacji (testy, lint, build) i commicie od razu PreProd+Prod, potem test dymny obu. Przy zmianie wspólnego frontu upewnij się, że nie rusza korków (żywy sklep), zanim wdrożysz. Zob. [[pasuje-ci-lokalny-runner]], [[pasuje-ammobox]].
