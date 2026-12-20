---
name: zebrani-fe-podkreslenie-scoped-do-inline-block
description: "Wskaźnik stanu (underline) pod tekstem w przycisku PrimeNG osadzaj absolute względem inline-block owijającego SAM tekst, nie marginesem względem przycisku"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 697e5418-d605-4382-b81f-a23b4e780960
  modified: 2026-09-02T10:15:20.126Z
---

Gdy element wskaźnika stanu (kreska aktywności/hover) ma pasować szerokością do samego tekstu wewnątrz przycisku PrimeNG (`[pButton]`), NIE próbuj dopasować jej marginesem wyliczonym z tokenu paddingu przycisku (`margin-inline: var(--p-button-padding-x)` czy podobne) — to krucha przybliżenie, które w praktyce nie trafia w rzeczywisty rendering.

**Poprawna technika** (research 2026-09-02, potwierdzony aktualnymi wzorcami UI): owiń sam tekst etykiety w `<span>` z `display: inline-block; position: relative` — kurczy się dokładnie do szerokości renderowanego tekstu. Kreskę osadź jako `position: absolute; inset-inline: 0` WEWNĄTRZ tego opakowania (nie względem przycisku ani zewnętrznego wrappera). Dzięki `position: absolute` element od razu wypada z przepływu, więc zmiana `opacity` nigdy nie zmienia wysokości pozycji — nie trzeba dodatkowo pilnować „kreska zostaje w przepływie o stałej wysokości".

**Why:** Pierwsza próba (margines na kontenerze rozciągniętym `align-items: stretch` do szerokości przycisku, wyliczony z `--p-button-padding-x`) dała kreskę złej szerokości i użytkownik ocenił efekt jako „jeszcze gorzej" niż wyjściowy błąd (kreska stykająca się z zaokrąglonymi rogami tła hover). Powód: realny rendering przycisku PrimeNG nie odpowiadał założeniu, że `padding-x` w pikselach da się odtworzyć marginesem na zewnętrznym elemencie o innej hierarchii box modelu.

**How to apply:** Za każdym razem, gdy trzeba wizualnie związać dekorację (underline, badge, wskaźnik) z szerokością TEKSTU wewnątrz komponentu bibliotecznego (nie całego komponentu z jego paddingiem), scop'uj dekorację do dedykowanego `inline-block` opakowania samego tekstu, nie próbuj tego policzyć z zewnątrz przez tokeny/marginesy. Zweryfikuj efekt realnym zrzutem ekranu (Playwright `browser_take_screenshot` na elemencie, nie tylko lint/test/build) — usterka wizualna tego typu nie objawia się w żadnym automatycznym teście.
