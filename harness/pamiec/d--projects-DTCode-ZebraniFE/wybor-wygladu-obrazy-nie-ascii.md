---
name: wybor-wygladu-obrazy-nie-ascii
description: "Warianty wyglądu do wyboru przez właściciela zawsze jako obrazy (PNG strony, render HTML/Figmy), nigdy podgląd ASCII w AskUserQuestion"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 89fe2a6e-1aa0-45d8-ab6b-848cb71bd376
  modified: 2026-12-21T12:04:40.485Z
---

Właściciel wybiera wygląd (układ, kolor, pierścień fokusu, makieta) tylko na obrazach: zrzut PNG prawdziwej strony z wariantem wstrzykniętym w przeglądarce albo render HTML lub Figmy, w obu motywach i na rozmiarach, których dotyczy wybór. Obrazy wysyłasz przez `SendUserFile`. `AskUserQuestion` wymienia wtedy tylko nazwy wariantów.

**Why:** 2026-12-21, Bug #3864. Właściciel dostał warianty pierścienia fokusu jako podgląd ASCII w pytaniu i odpowiedział: „podgląd ASCII to syf i nie da się wybrać”. Kazał dopisać to do zasad AI. Reguła jest w `Claude_Skills/harness/CLAUDE.md` › „Praca architekta” (commit ea33de1).

**How to apply:** decyzję o wyglądzie zbierasz w planie jako „wybór na podglądzie”. Przed pytaniem robisz krok z wariantami: dla strony aplikacji worker przeglądarkowy (`pwcli`) wstrzykuje CSS wariantu i robi zrzuty, dla nowego ekranu render HTML albo Figma. Pytasz dopiero po wysłaniu obrazów. Powiązane: [[decyzje-blokujace-z-gory-w-planie]].
