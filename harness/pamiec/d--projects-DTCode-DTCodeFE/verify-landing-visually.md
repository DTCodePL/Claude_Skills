---
name: verify-landing-visually
description: "Na landingu DTCode zawsze weryfikuj zmiany w przeglądarce (Playwright), nie tylko testami — Vitest nie łapie szwów, kontrastu ani niedziałającego autoplay"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 9ff0de4d-f04a-4171-8b8e-d20c6bc83376
  modified: 2026-07-20T21:05:37.583Z
---

Przy pracy nad publicznym landingiem DTCode zielone testy Vitest **nie** wystarczają jako dowód poprawności. Trzeba odpalić stronę w przeglądarce i obejrzeć realny render.

**Why:** przy przejściu na tła wideo wszystkie 109 testów było zielonych, a strona miała trzy widoczne defekty naraz: żaden film nie startował (`muted` jako atrybut ustawia tylko `defaultMuted`, więc polityka autoplay odrzucała `play()`), pasy `section-shell--sunken` tworzyły twarde poziome cięcia nad kadrem, a `--dt-color-text` renderował granat na granacie. Żadnego z nich nie dało się złapać testem jednostkowym — to były błędy kompozycji, kaskady CSS i API przeglądarki.

**How to apply:** po zmianach w `public/` uruchom dev server i przez Playwright sprawdź minimum: czy wideo faktycznie gra (`!video.paused`, rosnący `currentTime`), zmierzony kontrast tekstu do tła, zrzut ekranu styków między sekcjami, oraz Network (który wariant pliku poszedł). Dopiero potem raportuj gotowość. Patrz [[dtcode-design-preferences]] i [[layout-components-are-mandatory]].
