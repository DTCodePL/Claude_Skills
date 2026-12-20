---
name: gemini-redakcja-komentarzy
description: "Gemini A przy „usuń odwołania, zachowaj dlaczego” przepisuje komentarze na ogólniki i zgaduje fakty — w obszarach wysokiej stawki redakcję komentarzy daj Sonnetowi"
metadata:
  node_type: memory
  type: project
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-20T05:28:22.617Z
---

Noc 20.11.2026 (KOM-BE w pasu.je):
- **Problem.** Gemini A `gemini-3.8-flash-high` porządkował komentarze BE. Część komentarzy zamiast przyciąć napisał od nowa: w SQL zakupu etykiet, Polkurier, Polling i GetShipmentLabel.
- **Skutek.** Recenzja (Sonnet read-only) potwierdziła 3 P1 i około 20 P2:
  - zgubiona obrona w głąb przed drugim płatnym zakupem;
  - zgubiona idempotencja zapisu numeru;
  - prywatność dziennika;
  - zgadnięte fakty, np. „oczekujące” zamiast `OC`.
- **Naprawa.** Wykonało ją 6 briefów `wykonawca` (Sonnet) na podstawie starego tekstu z `1eebd0e`. Recenzja Gemini B: poprawne, 0 znalezisk w produkcji.

**Why:** Flash parafrazuje zamiast minimalnie edytować i wypełnia luki domysłem. W plikach niezmiennika gubi to uzasadnienia bezpieczeństwa.

**How to apply:**
- Redakcję komentarzy z zasadą „zachowaj dlaczego” w obszarach wysokiej stawki (płatności, zakupy, migracja, prywatność) dawaj Sonnetowi.
- Gemini wolno dać tylko mechaniczne zamiany z dokładnym tekstem.
- Po każdej takiej fali uruchom wykrywacz „< 55 % słów starego komentarza zachowanych” (skrypt w scratchpadzie sesji; logika: difflib na słowach hunku po odcięciu kodów).
- Skan resztek musi łapać też `CamelCase::metoda`, `.py:NN`, `<c>:NN</c>` oraz etykiety „niezmiennik (a)”, „z briefu” i „decyzja N”.

Powiązane: [[pasuje-uklad-jak-tachoping]], [[codex-darmowy-reset-98]].
