---
name: angular22-pulapki-nakladki-skanuj-kod
description: "Pułapki z nakładki „Skanuj kod” (PBI #2137) — inputBinding po konstruktorze, ngx-mask bez providera, rząd pieczątek po ekranie zamiast kontenera, transform tuszu poszerza scroll, urwany łańcuch wysokości w arkuszu Full"
metadata:
  node_type: memory
  type: project
  originSessionId: 90c23609-ad80-40fe-845a-b3e8ce48cf59
  modified: 2026-09-27T23:50:09.351Z
---

Odkryte 2026-09-22/23 przy nakładce „Skanuj kod” (PBI #2137); każde przeszło lint/test/build i wyszło dopiero w przeglądarce albo recenzji:

1. **`inputBinding` przy `createComponent` ustawia wejście PO konstruktorze.** Nakładka montowana przez powłokę (`mountLazyOverlay`) czytała `publicId()` w konstruktorze → zawsze `null` → wejście z `/k/<GUID>` otwierało formularz. Stan zależny od wejść → `ngOnInit`.
2. **`ngx-mask` celowo NIE jest w `app.config.ts`** (PBI #2172) — każdy konsument ma `providers: [provideNgxMask()]`. Bez tego `NG0201` przy tworzeniu komponentu i pusta ramka. Do 2026-09-28 `core/testing/test-providers.ts` dostarczał maski globalnie każdemu specowi, więc brak providera był niewidoczny w testach i trafił na pre-prod dwa razy (ustawienia PBI #1759, `/kup` Bug #2467). Od Buga #2467 globalnego providera nie ma — komponent bez własnego pada w swoim specu. **Nie przywracaj go do `test-providers.ts`**; nowy konsument maski dostaje provider w komponencie (najniższy wspólny przodek pól z maską).
3. **`zeb-stamp-row` przełączał 10→5 kolumn po szerokości EKRANU** (`@media sm`), więc karta w wąskim kontenerze na desktopie (dialog 24rem) się wylewała. Od PBI #2137: `container-type: inline-size` na hoście i `@container` z progiem 10×2rem+9×0.5rem.
4. **Animacja z `transform: scale(>1)` i `fill-mode: both` zostawia powiększony (niewidoczny) element**, który poszerza obszar przewijania → poziomy scrollbar. Efekty „rozlania” kończyć `fill-mode: backwards` ze stanem bazowym `opacity: 0; transform: none`.
5. **Siatka `grid-area: 1/1` do crossfade stanów potrzebuje `grid-template-columns: minmax(0, 1fr)`** — tor `auto` rośnie do `max-content` treści.
6. **Arkusz `BottomSheetDetent.Full`: `flex: 1` na treści nic nie da bez domkniętego łańcucha wysokości** (body arkusza → ciało panelu → ramka → komórka) — kamera zapadła się do 0 px.
7. Wspólny zegar `createCountdownSignal` (od PBI #2137 w `shared/countdown/`) oddaje `0`, nie `null`, gdy terminu brak — konsument, który rozróżnia „brak terminu” od „termin minął”, musi to zrobić sam (`computed` z `null`).
8. **Ujemny margines nie poszerza elementu z jawnym `inline-size: 100%`** — `align-items: stretch` absorbuje ujemny margines w szerokość tylko przy `inline-size: auto`; `:host { inline-size: 100% }` w `qr-camera.scss` przesuwał kamerę zamiast ją poszerzyć (16 px prześwitu z prawej, zmierzone). Przy „od krawędzi do krawędzi” przez ujemny margines ustaw `inline-size: calc(100% + 2 × padding)` wprost.

Powiązane: [[zrzut-wykonawcy-trzeba-obejrzec]], [[angular22-pulapki-kody-qr]], [[zebrani-skaner-kamera-pulapki]].
