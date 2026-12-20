---
name: figma-reuse-layout-component
description: "When designing a new page/screen in Figma, reuse the existing layout component instead of building standalone frames"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 33f556a9-1050-490b-8817-a1a751372691
---

Projektując nową stronę/ekran w Figmie dla UstawoŻerca, ZAWSZE reużywaj istniejącego komponentu **layout** (shell), a nie buduj samodzielnych ramek od zera. Np. strony auth/publiczne osadzaj w layoucie auth (odpowiednik kodowego `AuthLayout`: panel marki + kolumna treści), a maile w wspólnym layoucie maila (header z logo / body / footer, jak `PasswordReset`).

**Why:** spójność wizualna z resztą aplikacji i zgodność 1:1 kod↔design; layout jest źródłem struktury strony.

**How to apply:** przed projektowaniem znajdź w pliku Figma odpowiedni komponent/frame layout i wstaw treść do jego slotu; nie odtwarzaj nagłówków/paneli ręcznie. Potem implementuj kod tak, by strona renderowała się w tym samym shellu (route pod właściwym layout-shellem). Powiązane: [[ux-changes-update-figma]].
