---
name: figma-motion-not-in-instances
description: Figma odmawia zapisu klatek kluczowych wewnątrz instancji — ekran do animacji musi być odpiętą ramką
metadata: 
  node_type: memory
  type: project
  originSessionId: b65aa195-ebc1-4159-89cf-e3023bf8acba
  modified: 2026-08-04T14:36:02.174Z
---

`applyManualKeyframeTrack` rzuca **`Cannot write animations to instance sublayers via the plugin API`** dla każdego węzła leżącego wewnątrz instancji — także dla treści wstawionej do **prawdziwego slotu** (`SLOT`) instancji layoutu. Slot przyjmuje dzieci przez `appendChild` bez błędu, ale animować ich już nie można.

To bezpośrednio zderza się z [[figma-layout-public-real-slots]]: ekran statyczny ma być instancją `Layout/Public/*`, ekran **animowany** nie może nią zostać.

**Obejście (użyte na stronie `404`, 2026-08-04):** zbuduj ekran jak zwykle jako instancję layoutu, a potem wywołaj `screen.detachInstance()`. Zewnętrzna powłoka staje się zwykłą `FRAME`, natomiast zagnieżdżone `Header` i `Footer` **pozostają instancjami** swoich komponentów — więc większość layoutu dalej propaguje się z design systemu. Traci się wyłącznie propagację samego szkieletu (kolejność header/slot/footer).

Dwie pułapki towarzyszące:

- **Identyfikatory wewnątrz instancji są nietrwałe.** Węzeł wstawiony do slotu dostaje id w postaci `I<instancja>;<slot>;<węzeł>`, a `getNodeByIdAsync` na id zwróconym przy tworzeniu potrafi zwrócić `null` w kolejnym wywołaniu. Wyszukuj po nazwie (`root.findAll(n => n.name === …)`), nie po zapamiętanym id. Po `detachInstance()` identyfikatory znowu się zmieniają.
- **`export_video` działa tylko na ramce najwyższego poziomu**, a `get_screenshot` pokazuje wyłącznie stan spoczynku — ruch weryfikuj renderem i `ffmpeg -ss <t> -i anim.mp4 -frames:v 1`.

**Why:** Zbudowałem kompletny ekran 404 w slocie instancji, zanim okazało się, że cała warstwa ruchu jest w nim niewykonalna. Kolejność „najpierw odepnij, potem animuj" oszczędza przebudowę.

**How to apply:** Jeśli zadanie zawiera animację, odepnij instancję layoutu **zanim** zaczniesz wpinać klatki kluczowe. Powiązane: [[figma-paint-opacity-silently-dropped]].
