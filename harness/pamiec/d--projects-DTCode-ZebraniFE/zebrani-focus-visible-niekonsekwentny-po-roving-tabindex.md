---
name: zebrani-focus-visible-niekonsekwentny-po-roving-tabindex
description: "Gdy @angular/aria (albo inny roving-tabindex) przenosi fokus programowo po otwarciu menu, natywny pierścień :focus-visible pojawia się niekonsekwentnie — polegaj na własnym atrybucie stanu (data-active), nie na CSS-owej heurystyce przeglądarki"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 697e5418-d605-4382-b81f-a23b4e780960
  modified: 2026-09-02T11:00:43.313Z
---

Wzorce menu z roving tabindex (`@angular/aria` `ngMenu`/`ngMenuItem`, ARIA APG menu pattern) przenoszą **realny fokus DOM** na pozycję `data-active` już przy samym otwarciu menu — również wtedy, gdy trigger otworzono myszą, nie tylko klawiaturą. Przeglądarka decyduje **heurystyką, nie regułą**, czy fokus ustawiony w ten sposób „zasługuje” na widoczny pierścień `:focus-visible` — stąd obserwowalny efekt „czasem pierścień się pokazuje, czasem nie”, niezależny od kodu, tylko od tego, jak przeglądarka oceniła łańcuch interakcji.

**Where found:** `LanguageSwitcher` w nagłówku publicznym Zebrani.pl (`language-switcher.scss`, 2026-09-02). Użytkownik zgłosił niekonsekwentną ramkę wokół pozycji dropdownu języka. Zweryfikowane empirycznie w przeglądarce: `el.matches(':focus-visible')` zwracało `false` mimo że `document.activeElement === el` (prawdziwy fokus DOM był ustawiony) — to PrimeNG-owa reguła `.p-button:focus-visible { box-shadow:...; outline:...; }`, która czasem trafia, czasem nie.

**Jak naprawić:** jeśli komponent ma już własny, deterministyczny atrybut stanu ustawiany przez bibliotekę JS (np. `[data-active='true']` z `@angular/aria`, niezależny od CSS-owej heurystyki `:focus-visible`), zeruj natywny pierścień fokusu tokenami presetu (`--p-button-{severity}-focus-ring-color: transparent`, `--p-button-{severity}-focus-ring-shadow: none` — nie `::ng-deep`/`.p-*`) i polegaj wyłącznie na tym atrybucie do pokazania podświetlenia. To NIE osłabia dostępności klawiaturowej — `data-active` pokazuje się identycznie i deterministycznie dla klawiatury i myszy, w przeciwieństwie do niekonsekwentnego `:focus-visible`.

**How to apply:** Przed usunięciem jakiegokolwiek pierścienia fokusu zweryfikuj, że istnieje alternatywny, zawsze-widoczny sygnał stanu (background, waga tekstu, znacznik) — inaczej usunięcie pierścienia realnie zaszkodzi użytkownikom klawiatury. Sprawdź empirycznie realnym `el.matches(':focus-visible')` i `document.activeElement`, nie tylko wizualnie — sam fakt "wygląda źle na screenshocie" nie mówi, czy przyczyna jest w CSS czy w heurystyce przeglądarki.
