---
name: zebrani-skaner-kamera-pulapki
description: "Skaner QR w /personel — trzy pułapki zmierzone 2026-09-16 (autoplay/muted, ng-content montuje kamerę bez otwarcia okna, SSR bez cookie Path=/api/staff) i jak testować kamerę w Playwright MCP"
metadata: 
  node_type: memory
  type: project
  originSessionId: c5cd11da-5de7-4d2d-92ba-fc86073bc9d6
  modified: 2026-09-16T22:17:56.523Z
---

Skaner kodu (`staff/services/qr-scanner.ts`, `barcode-detector/ponyfill` + lokalny
`public/wasm/zxing_reader.wasm` z `node_modules` przez `assets`) — trzy defekty, których
testy jednostkowe nie łapały, a które widać dopiero w żywej przeglądarce:

1. **`autoplay muted` w szablonie nie wystarcza.** Atrybut `muted` na `<video>` tworzonym
   przez framework NIE ustawia właściwości `video.muted` (zmierzone: `false`), a bez
   gestu użytkownika `play()` niewyciszonego wideo rzuca `NotAllowedError` → fałszywa
   „odmowa aparatu”; bez jawnego `play()` element zostaje `paused` i detekcja widzi tylko
   pierwszą klatkę. Zawsze: `video.muted = true; video.srcObject = stream;
   from(defer(() => video.play()))`.
2. **`<ng-content>` montuje treść razem z hostem, nie z otwarciem okna.** Kamera
   w `zeb-staff-scanner-dialog` startowała przy wejściu na pulpit. Treść z kamerą
   (i każdą inicjalizacją w `afterNextRender`) owijaj `@if (open())`.
3. **SSR nie ma cookie sesji sprzedawcy** (`Path=/api/staff` — przeglądarka nie dołącza go
   do żądania strony), więc każde żądanie serwerowe kończyło się 401, efekt uboczny
   nawigował na logowanie i Angular oddawał 302 — głęboki link `/personel/karta/{kod}`
   ginął. Trasy `personel/**` są `RenderMode.Client` z tego powodu; nie „naprawiaj” tego
   powrotem na `Server`.

**How to apply (testy kamery):** Playwright MCP nie przyjmuje flag Chromium ani
`page.route`; działa `page.addInitScript` ze stubem `navigator.permissions.query`
i `navigator.mediaDevices.getUserMedia = async () => canvas.captureStream()`, a obraz QR
generuje `zxing-wasm/full` (`writeBarcode(text, { format: 'QRCode' }).svg`) w Node —
pełny przebieg rozpoznania sprawdzony tą drogą. `page.on('request'/'framenavigated')`
w `browser_run_code_unsafe` zrywa połączenie MCP („Connection closed”) — trace przez
`browser_network_requests` po nawigacji. Pokrewne: [[zebrani-ssr-guard-przekierowuje-zalogowanego]].
