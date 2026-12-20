---
name: figma-nieaktualna
description: "Od 2026-10-28 właściciel uznał plik Figma DTCode za nieaktualny — nowe ekrany budować z istniejących komponentów i tokenów FE, nie z makiet"
metadata:
  node_type: memory
  type: feedback
  originSessionId: a26e67e8-ca88-46ec-8657-3571d6c2710b
  modified: 2026-10-28T11:25:21.702Z
---

Przy zleceniu panelu logowania i pulpitu (2026-10-28) właściciel powiedział: „Olej figmę, ona jest nieaktualna. Musisz zbudować to samemu bazując na tym co jest już w aplikacji na FE."

**Why:** makiety Auth i `Layout/Desktop/Admin` w Figmie (opisane w [[dtcode-figma-file]]) powstały 2026-07-20 i nie odzwierciedlają obecnego FE (m.in. cinematic landing, tokeny `--dt-*`).

**How to apply:** dla ekranów FE DTCode nie otwieraj Figmy ani nie planuj briefów z `get_design_context`; wzorce bierz z kodu (`public/contact`, `layout/public-layout`, `foundations.scss`). Bramka „wykonawca ekranu z Figmy" nie dotyczy takich briefów, więc wykonawcą może być Muse/Gemini. Notatki o Figmie traktuj jako historyczne, dopóki właściciel nie powie inaczej.
