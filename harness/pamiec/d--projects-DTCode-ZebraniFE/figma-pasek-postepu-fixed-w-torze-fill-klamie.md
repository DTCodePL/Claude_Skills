---
name: figma-pasek-postepu-fixed-w-torze-fill-klamie
description: Wypelnienie paska postepu o stalej szerokosci w pikselach pokazuje zadany procent tylko przy szerokosci bazowej komponentu — w kazdej realnej instancji klamie
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-11T19:19:33.458Z
---

Tor paska postępu jest zwykle `FILL`, więc jego szerokość zmienia się z każdą instancją. Wypełnienie o **stałej szerokości w pikselach** trzyma wtedy stałą liczbę pikseli, a nie stały procent — i pokazuje zadaną wartość **wyłącznie przy szerokości bazowej komponentu**, której w produkcie zwykle nigdzie nie ma.

Zmierzone 2026-08-11 na karcie klienta w onboardingu właściciela: 63 % zaprojektowane przy karcie 440 renderowało się jako 58 % przy 472, 70 % przy 400 i **94 % przy 304**. Wszystkie trzy wyglądały wiarygodnie, bo pasek jest ozdobą obok liczby — nikt nie mierzy paska linijką.

**Poprawka:** `Tor.layoutMode = 'NONE'`, a `Wypelnienie` na `constraints.horizontal = 'SCALE'`, `x = 0`, szerokość = procent × szerokość toru w tym wariancie. Wtedy proporcja przeżywa każdą szerokość. Ustawienie `layoutMode = 'NONE'` zeruje `layoutSizing*` dzieci, więc pozycję i `constraints` ustaw w **drugim przebiegu**, po odczycie.

**Dowód bierz z żywej instancji, nie z komponentu.** Odczytaj `Wypelnienie.width / Tor.width` na instancji o innej szerokości niż bazowa — na komponencie procent wyjdzie poprawnie zawsze, także wtedy, gdy jest zepsuty.

**Why:** Tabela procentów w specyfikacji wygląda na wykonaną, odcisk strukturalny ją potwierdza, a mimo to żaden ekran nie pokazuje zaprojektowanej wartości. Błąd jest niewidoczny dla audytu, który czyta komponent zamiast instancji.

**How to apply:** Każdy element o szerokości proporcjonalnej — pasek postępu, miernik, wykres słupkowy — buduj na `constraints SCALE`, nigdy na pikselach. Powiązane: [[figma-resize-nie-ustawia-fixed]], [[figma-green-audit-false-positives]].
