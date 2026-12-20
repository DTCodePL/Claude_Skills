---
name: figma-content-components-on-feature-page
description: "W pliku Figma Zebrani.pl komponenty treści leżą na stronie swojej funkcji, a powłoki layoutu na własnej stronie Layout/* — strona Components jest tylko dla atomów"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 03ad124d-3d35-4b3d-abc2-5b3b8beb6582
  modified: 2026-08-04T09:16:16.826Z
---

W pliku Figma Zebrani.pl **komponent treści danego ekranu leży na stronie tego ekranu**, a nie na `Components`. Powłoka layoutu leży na **własnej stronie `Layout/*`**. Strona `Components` jest zarezerwowana dla atomów używanych wszędzie (`Brand/Logo`, `Zebrani/NavItem`, `Zebrani/AccountTrigger`) i dla składowych layoutu publicznego, które tam już historycznie stoją.

- `Zebrani/RegisterCard/Krok1`, `Zebrani/BlokZgod`, `Zebrani/PasswordMeter` → strona `Public/Register`
- `Zebrani/EmailBody/Register` → strona `Mail/Register`
- `Layout/Email/Header`, `Layout/Email/Footer` → strona `Layout/Email`

**Why:** 2026-08-04 przy makiecie maila potwierdzającego zbudowałem ciało wiadomości jako komponent na `Components` i user to zatrzymał („czemu ty to body robisz w komponentach zamiast w dedykowanej stronie"). Konwencja była do odczytania z `Public/Register` — komponenty treści stoją tam obok ekranów, na tej samej stronie — ale przeczytałem tylko połowę wzorca: zobaczyłem, że składowe layoutu publicznego są na `Components`, i uogólniłem to na wszystko. Rozsypuje to nawigację: strona funkcji przestaje być samowystarczalna, a `Components` puchnie o rzeczy używane w jednym miejscu.

**How to apply:** Zanim postawisz komponent, zapytaj, ilu ekranów dotyczy. Jeden ekran → strona tego ekranu, obok jego ramek. Powłoka wielu ekranów jednego obszaru → własna strona `Layout/<Obszar>`. Dopiero atom używany w wielu obszarach → `Components`. Sprawdź też, czy user nie założył już pustej strony pod to, co budujesz — `Layout/Email` (`343:11978`) czekała pusta, a ja jej nie zauważyłem, bo odpytałem listę stron zanim powstała. Powiązane: [[zebrani-figma-file-layout]], [[figma-views-start-from-layout-instance]].
