---
name: figma-multiselect-chipy-tylko-w-active
description: Biblioteczny Muti-Select (Zebrani) modeluje chipy tylko w State=Active; spoczynkowy wybór wielokrotny składa się z Active + Focused=false + styl obrysu z Default; zawijanie chipów wymaga FILL na ramce Chips
metadata: 
  node_type: memory
  type: project
  originSessionId: bee0f740-d673-4dbe-8072-628e064f22d2
  modified: 2026-09-14T17:52:18.986Z
---

Zestaw `Muti-Select` w bibliotece `Primeng Design system (Zebrani)` (key `5e5c7ab0be0101af54be60cb6d1f8a1259ff828e`, osie `State=Active|Default|Error|Disabled`, boole `Chips#783:5`, `Focused#783:6`) **nie ma chipów w `State=Default`** — ramka `right` jest tam pusta. Chipy (`Chips` → dwie instancje `Chip` z tekstem `Chip Name`) istnieją wyłącznie w `State=Active`, razem z `Listbox` sterowanym `Focused`. To LIBRARY GAP, zmierzony 2026-09-14 przy `Zebrani/QrCodes/DialogGenerate`.

Przepis na pole wielokrotnego wyboru **w spoczynku** z dwoma wybranymi wartościami:

1. `createInstance()` z wariantu `State=Active`, `setProperties({Chips: true, Focused: false})` — instancja ma 48 px, Listbox ukryty.
2. `await inst.getMainComponentAsync()` przed `findAll` (dzieci leniwe — [[figma-dzieci-instancji-ladowane-leniwie]]).
3. Obrys `Active` to 2 px w stylu fokusu; przepnij **oba**: `input.strokeWeight = 1` i `await input.setStrokeStyleIdAsync(styleIdZDefault)` (styl odczytaj z `State=Default`, nie wpisuj koloru).
4. Chipy edytuj po nazwie `Chip Name`; chip ma szerokość HUG (172/162 px dla nazw programów).

**Zawijanie na wąskim polu (328 px):** samo `chipsFrame.layoutWrap = 'WRAP'` nic nie daje, bo ramka `Chips` ma szerokość HUG i rozciąga się do 342 px. Najpierw `chipsFrame.layoutSizingHorizontal = 'FILL'`, dopiero potem `WRAP` + `counterAxisSpacing`, a potem łańcuch `HUG` w pionie: `Chips → right → Muti-Select-Input → instancja`. Pole rośnie 48 → 96 px, więc ciało o sztywnej wysokości trzeba zmierzyć od nowa ([[figma-zestaw-wariantow-nie-rosnie]]).

**Why:** pierwsza sonda z `State=Default` wyglądała jak pusty select i sugerowała, że biblioteka w ogóle nie ma multiselectu z chipami; druga próba zawinięcia „przeszła” bez błędu i bez efektu. Oba ślepe zaułki są ciche.

**How to apply:** przy kolejnym polu wielokrotnego wyboru w Figmie nie szukaj „Default z chipami” i nie buduj własnego — użyj przepisu wyżej. Dla etykiet przycisków dłuższych niż 156 px na mobile pozwól tekstowi zawinąć się (`FILL` + `textAutoResize='HEIGHT'`, stopka `HUG`) zamiast forkować kopię (WP-NAKLADKI). Powiązane: [[primeng-first-in-figma]], [[figma-rozszerzenie-zestawu-przez-appendchild]].
