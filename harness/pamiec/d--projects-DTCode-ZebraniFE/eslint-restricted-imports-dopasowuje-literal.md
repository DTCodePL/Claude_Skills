---
name: eslint-restricted-imports-dopasowuje-literal
description: "no-restricted-imports nie rozwija klamer i dopasowuje literał importu, nie ścieżkę rozwiązaną — dwie ciche pułapki przy bramce na ścieżki"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: fddcc6d0-0f19-4cb4-9594-71fc9e3b8ee0
  modified: 2026-09-08T08:47:56.568Z
---

`no-restricted-imports` (`patterns.group`) ma dwie pułapki, które **nie dają żadnego
błędu konfiguracji** — reguła po prostu nic nie łapie albo łapie za dużo:

1. **Nie rozwija klamer.** `'../{core,shared,layout}/**'` nie dopasowuje niczego.
   Każdy wariant musi być osobnym wpisem w tablicy.
2. **Dopasowuje literał importu, nie ścieżkę rozwiązaną.** `'../theme/**'` trafia
   w `../theme/theme-mode` niezależnie od tego, czy rozwiązuje się do obszaru
   `src/app/theme`, czy do podkatalogu `src/app/core/theme`. Zanim wpiszesz nazwę
   obszaru do wzorca, sprawdź `find src/app -mindepth 2 -type d -name <nazwa>` —
   jeśli kolizja istnieje, wzorzec odrzuci legalny kod.

**Dlaczego:** pułapka 1 daje fałszywe poczucie bezpieczeństwa (zielony lint na
niedziałającej bramce), pułapka 2 blokuje kod zgodny z regułą. W ZebraniFE
(PBI #1967) obie wystąpiły w jednym zadaniu — pierwsza przepuściła
`../../core/session/session`, druga wywaliła `core/auth` → `../theme/theme-mode`.

**Jak stosować:** każdą bramkę na ścieżki testuj **w obie strony** — zielony lint
nie jest dowodem, dopóki celowo wstawiony zakazany import nie wywali runa.
Do przywracania pliku po takiej próbie używaj kopii, **nie `git checkout --`**:
gdy reszta pracy jest niezacommitowana, checkout cofa ją razem z próbą.
Powiązane: [[skrypt-przed-audytem-agentowym]], [[podmiana-nadmiarowa-jest-niewidoczna]].
