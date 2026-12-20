---
name: zebrani-srodowisko-produkcyjne-mikrus
description: "Produkcja Zebrani.pl to dedykowany serwer mikr.us; operator polski, ale serwery stoją w Finlandii — oba fakty trzeba podawać osobno"
metadata:
  type: project
---

**Środowiskiem produkcyjnym Zebrani.pl jest dedykowany serwer u operatora `mikr.us`** —
rozstrzygnięte przez właściciela produktu 2026-08-28, zapisane w `DEC-SRODOWISKO-PRODUKCYJNE`.
Osobny od przedprodukcji i **niedzielony z żadnym innym produktem** (przedprodukcja
`jan211.mikrus.xyz` jest dzielona z UstawoŻercą).

**Fakty zweryfikowane u źródła — nie zgaduj ich ponownie:**

| Co | Wartość |
| --- | --- |
| Podmiot | **UW-TEAM.org Jakub Mrugalski** (JDG, więc bez KRS) |
| NIP | `6821639338` |
| Siedziba | Miłocice, Polska |
| Serwery | **Finlandia, Helsinki — serwerownia Hetzner**, fiński adres IP |

Źródła: `https://mikr.us/regulamin_i_polityka.html` (podmiot, NIP, siedziba) oraz `https://mikr.us/`
(lokalizacja — „W Finlandii (Helsinki, serwerownia Hetzner)"). **Regulamin NIE podaje lokalizacji
serwerów** — jest tylko na stronie głównej.

**Siedziba operatora i lokalizacja serwerów to dwie różne rzeczy i polityka prywatności musi
podać obie.** Odbiorcę interesuje, gdzie leżą jego dane, nie tylko z kim mamy umowę.

**Skutek dla RODO: hosting nie powoduje przekazania do państwa trzeciego** — Polska i Finlandia
w EOG, Hetzner niemiecki. To odpowiedź **inna niż u pozostałych dostawców** produktu, gdzie
kontrahentem dla EOG jest spółka irlandzka, ale dane płyną dalej do USA w ramach grupy.

**Dwie rzeczy, które z tego wyboru NIE wynikają:**

- **umowa powierzenia z operatorem nie istnieje** — `art. 28 RODO` jej wymaga, a publiczne
  dokumenty mikr.us jej nie oferują. Wybór dostawcy to nie umowa z dostawcą;
- **Hetzner jest dalszym podmiotem przetwarzającym** — nie naszym kontrahentem, więc wymagania
  wobec niego pokrywa umowa operatora, nie nasza polityka.

**Tabela środowisk w obu repozytoriach zaktualizowana 2026-09-15**: prod = `zebrani.pl`
(dedykowany mikr.us, wciąż „not built yet"), pre-prod = domena **`pre.zebrani.pl`** przed
`jan211.mikrus.xyz:40192`. Każdy nowy host musi trafić do `angular.json` › `security.allowedHosts`
(HTTP 400 bez wpisu) i wymaga PRZEBUDOWY obrazu — lista jest wkompilowana w bundle. W dniu
wpisu `pre.zebrani.pl` rozwiązywał się jeszcze na parking SEOHOST (188.210.221.221), nie na
mikr.us (135.181.138.249) — DNS do przełączenia przez właściciela.

Powiązane: [[dtcode-to-nie-podmiot-prawny]]
