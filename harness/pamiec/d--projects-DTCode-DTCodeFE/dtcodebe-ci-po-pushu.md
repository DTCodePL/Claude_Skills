---
name: dtcodebe-ci-po-pushu
description: "DTCodeBE — po pushu na main sprawdzaj workflow „CI (BE)”, nie tylko deploy; CI ma nowsze SDK niż lokalne"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 372e653c-2758-4fca-a0e7-b3f8b6e416a5
  modified: 2026-12-15T13:13:14.037Z
---

Po każdym pushu do DTCodeBE czekasz na zielony workflow **„CI (BE)”** (Build Release + format + testy), a nie tylko na `deploy-mikrus.yml`. Deploy buduje sam obraz aplikacji bez projektu testów, więc przechodzi przy czerwonym CI.

**Why:** 15.12.2026 CI było czerwone przez 6 pushy (od `7c5ae06`), a ja meldowałem sukces na podstawie wdrożenia; właściciel to wyłapał („build na cicd się wywala, to jak ty to deployujesz”). Przyczyna: CI instaluje najnowsze SDK `10.0.x` (`actions/setup-dotnet`), lokalnie jest 10.0.405 — nowa reguła CA2027 (`Task.WhenAny` z `Task.Delay`) była błędem tylko na CI.

**How to apply:** po pushu `gh run list --workflow "CI (BE)" --limit 1` i `gh run watch`; meldunek „wdrożone” dopiero przy zielonym CI. Lokalny `dotnet build` nie zastępuje CI, dopóki lokalne SDK jest starsze. Zob. [[dtcode-deploy-topology]].
