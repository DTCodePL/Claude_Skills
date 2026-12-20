---
name: projektowanie-bez-manier-ai
description: "W makietach i tekstach UI bez długich myślników i strzałek pisanych znakami; komunikaty, pole hasła i walidacja jak w PrimeNG"
metadata:
  node_type: memory
  type: feedback
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-12-08T12:09:44.029Z
---

Przy projektowaniu ekranów (makiety HTML, Figma, teksty UI i e-maili) Damian nie chce typowych manier tekstów AI:
- długich myślników łączących zdania („—”);
- strzałek pisanych znakami w napisach, np. „← Wróć na stronę zawodów”.

Elementy interfejsu mają wyglądać jak komponenty PrimeNG (Aura), nie jak własne wynalazki:
- komunikaty jak `p-message` (nad formularzem z ramką, przy polu wariant `simple`);
- „Pokaż hasło” jako ikona oka w polu (`p-password` z `toggleMask`), nie osobny przycisk;
- pole z błędem jak `p-invalid`: tylko czerwony obrys, tło bez zmian.

Prosty moduł ma mieć proste komunikaty: odrzucił „Logowanie na to konto jest wstrzymane do 18:42…” jako przekomplikowane.

Stała treść strony to nie komunikat: 8.12.2026 Damian ocenił ważne informacje dojazdu w kolorowych ramkach `p-message` (ostrzeżenie pomarańczowe, informacja niebieska) jako „AI slop” i wybrał neutralną kartę z nagłówkiem, ikonami w kolorze tekstu i linią między punktami. `p-message` zostaje dla stanów i odpowiedzi systemu (błąd, wynik akcji), nie dla stałych wskazówek. Bez kolorowych teł, kolorowych ramek i pasków akcentu z lewej; ważność daje typografia i miejsce.

**Why:** uwagi do makiety logowania MPLRT (2026-11-25); organizatorka jest nietechniczna, a projekt stoi na PrimeNG 22.
**How to apply:** każdy brief makiety lub Figmy dla projektów DTCode ma te zasady wprost; przed pokazaniem makiety przeszukaj teksty pod kątem „—” i strzałek. Zob. [[wyglad-najpierw-makieta-html]].
