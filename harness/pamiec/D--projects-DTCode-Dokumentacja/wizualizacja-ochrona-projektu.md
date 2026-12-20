---
name: wizualizacja-ochrona-projektu
description: Podglądy stron wysyłane klientom mają mieć ochronę przed skopiowaniem (także przez AI) i stopkę DTCode z logo
metadata:
  type: feedback
---

Podgląd strony dla klienta ma mieć: znak wodny, zastrzeżenie praw czytelne dla ludzi i AI, stopkę „Zaprojektowane przez DTCode” z logo i kontaktem oraz blokadę narzędzi AI na serwerze.

**Why:** właściciel (2026-12-11) nie chce, żeby klient wziął darmowy projekt i odtworzył go przez AI. Uważa, że model, który raz odmówi, trzyma się odmowy, a prośba o usunięcie znaku wodnego ją wywołuje.

**How to apply:** wzór jest w `Dokumentacja/Wizualizacje/InstalatorstwoElektryczneTomaszBeczkowski/aplikacja/src/app/podglad/` i `src/index.html`; blokada dla wszystkich adresów `/wizualizacje` w `DTCodeFE/src/refuse-ai-tools.ts`. Testy żywej strony uruchamiaj z nagłówkiem zwykłej przeglądarki, bo HeadlessChrome i curl dostają informację o braku zgody. Zobacz też [[wizualizacja-ma-sprzedawac]].
