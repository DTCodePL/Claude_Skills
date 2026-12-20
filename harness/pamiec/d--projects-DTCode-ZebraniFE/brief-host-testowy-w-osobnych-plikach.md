---
name: brief-host-testowy-w-osobnych-plikach
description: "Host testowy w ZebraniFE to osobne pliki *-test-host.{ts,html,scss} — lint zakazuje inline template także w specach; brief musi je objąć zakresem"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 23e454b7-ade8-4fc9-8725-3bbbdf7e1b26
  modified: 2026-09-29T22:47:07.497Z
---

2026-09-29, PBI 2460 (brief B4, specy helperów fokusu): brief pozwalał trzymać komponent-host
w pliku spec z inline `template:`. Spark zatrzymał się słusznie — `no-restricted-syntax`
w `eslint.config.mjs` zakazuje inline `template:` w `**/*.ts` bez wyjątku dla specy, a w repo
nie ma ani jednego `@Component` w `*.spec.ts`.

**Why:** zakres „tylko 2 pliki spec” + „eslint czysty” był sprzeczny; stracony jeden przebieg.

**How to apply:** gdy test potrzebuje hosta (projekcja treści, `[formField]` na natywnych
inputach, kilka komponentów naraz), zakres briefu obejmuje `<nazwa>-test-host.ts/.html/.scss`
obok testowanego pliku — wzorzec `overlay-panel-test-host`, `settings-section-test-host`
(`templateUrl` + `styleUrl`, `OnPush`, selektor `zeb-…-test-host`, JSDoc „wyłącznie dla specu”,
`.scss` z samym komentarzem). Komponent testowany wprost przez `TestBed.createComponent` hosta
nie potrzebuje. Zob. [[workerzy-indeks]].
