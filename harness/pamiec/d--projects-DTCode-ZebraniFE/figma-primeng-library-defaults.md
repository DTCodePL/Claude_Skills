---
name: figma-primeng-library-defaults
description: Domyślne wartości i realne nazwy wariantów komponentów PrimeNG w pliku Figma Zebrani.pl — nie zgaduj ich
metadata: 
  node_type: memory
  type: reference
  originSessionId: 4fb954dc-1f16-42b5-a66a-03d685ade51f
  modified: 2026-08-17T12:51:21.377Z
---

Domyślne wartości właściwości w bibliotece `Primeng Design system (Zebrani)` są **odwrotne do intuicji** i psują makietę po cichu. Zweryfikowane odczytem 2026-08-03:

- **`Button` ma OBIE ikony domyślnie włączone** — `Pre-Icon#809:0` i `Post-Icon#932:11` mają `defaultValue = true`. Bez jawnego wyzerowania każdy przycisk renderuje się z dwiema przypadkowymi ikonkami po bokach etykiety. To samo dotyczy `Input` (`Pre-Icon#742:6`, `Post-Icon#742:10`).
- **`Messages` nie ma wartości `Warn`** — realne opcje to `Info`, `Success`, `Warning`, `Error`. `Danger` też nie istnieje: kanoniczna nazwa błędu to `Error`, zgodnie z `MessageSeverity` w PrimeNG.
- **`Input` z `Post-Icon = true` pokazuje `circle-off`**, nie ikonę związaną z rolą pola. Podmiana zagnieżdżonej instancji przez `swapComponent` jest **obowiązkowa**, nie kosmetyczna — np. na `eye` / `eye-slash` przy polu hasła.
- **Teksty w instancji `Input` to zwykłe węzły TEXT o nazwie `Placeholder`**, nadpisywane przez `.characters`, a nie przez właściwości komponentu. Pierwszy w kolejności to etykieta, ten wewnątrz `Frame 148` to treść pola, kolejne to teksty pomocnicze.
- **`Checkbox` ma tylko `State = Default | Active`** — nie ma stanu błędu. Błąd zgody musi nieść osobny tekst obok, nie wariant pola.
- **`Tag` rodzi się z ikoną `ban`** — przekreślonym kółkiem, znakiem zakazu. Na makiecie Ustawień **30 z 33 znaczników** sygnalizowało w ten sposób sukces (`Potwierdzony`, `Opłacona`, `Wszystko działa`). Ikonę trzeba podmienić przy każdym użyciu. Nikt tego nie zauważył przez cały cykl budowy — wychodzi dopiero, gdy zapytasz o `mainComponent.name` zagnieżdżonej ikony, bo nazwa węzła nadal brzmi neutralnie (zweryfikowane 2026-08-14). **Powtórzone 2026-08-17 na `Logged/Owner/ChangeSubscription`: osiem tagów, wszystkie `ban`** — „Powodzenie" i „Odmowa metody płatności" wyglądały identycznie. Wyłapał to człowiek, nie ja.
  - **Kanoniczna mapa ikon severity jest zapisana w opisie komponentu `Messages`:** „Ikony niosą znaczenie niezależnie od koloru: **check-circle, info-circle, exclamation-triangle, times-circle**". Nie wymyślaj własnej — Success → `check-circle`, Info → `info-circle`, Warning → `exclamation-triangle`, Error/Danger → `times-circle`.
  - Klucze w bibliotece `Primeng Design system (Zebrani)`: `check-circle` `e1257d96ae4fbdf28cd916f9bcd98b8ccc1e2a24`, `exclamation-triangle` `4373d74dc60005c40871b1e39dee084b000b4420`, `times-circle` `6bfc16459650fa29c6817663d6398d3d6f88d05d`, `exclamation-circle` `b490bd0d9adc4ed81cbf76449f24255cb8c26c07`, `clock` `20df4f071f343916ecf2ffc50fd656397aba6d3c`, `credit-card` `bc5b927663ca62d9f079f4b4ea5a34f84d695032`.
  - **Stan „w toku" to `Info`, nie `Warning`.** Przeliczanie i płatność w toku nie są ostrzeżeniami.
- **`NumStepper` to NASZ komponent, nie PrimeNG** — i **nie jest opublikowany do biblioteki**, więc `importComponentSetByKeyAsync` zwraca „not found". Sięgaj po niego przez `getNodeByIdAsync("1971:11403")`; osie: tylko `Motyw = Light | Dark`, geometria stała 114×38. Ma to znaczenie przy pisaniu wyjątków: rezygnacja z niego to rezygnacja z **własnego** komponentu, a nie „odtwarzanie PrimeNG we własnym HTML" — zakaz w `AGENTS.md` celuje więc gdzie indziej niż przy kontrolce PIN. **Precedens `DEC-KONTROLKA-PIN-WLASNA` nie żyje w dokumentacji produktowej** — jest w `ZebraniFE`: wyjątek w `AGENTS.md` (FE · Figma Design System & Brand Assets) oraz `docs/agents/fe-wyjatki-marki.md`. Szukanie go w `Zebrani/decyzje/` daje pustkę (zweryfikowane 2026-08-17).
- **`Menuitem-Link` (klucz `da68a541ca31f18fd8a8367192cbf41034d7d9e4`) nie ma ANI właściwości tekstowej, ANI `INSTANCE_SWAP`** — ma dokładnie cztery: `Pre-Icon#1009:0` i `Post-Icon#1009:3` (BOOLEAN) oraz `Type` i `State` (VARIANT). Etykietę ustawia się nadpisaniem węzła TEXT `Menu Item` w instancji, a ikonę przez `swapComponent` na zagnieżdżonej instancji ikony. Oba to legalne override'y — instancja zostaje podpięta. Brief każący „ustawić tekst i ikonę przez `setProperties`" jest niewykonalny (zweryfikowane 2026-08-05).

**Why:** Trzech niezależnych wykonawców przewróciło się na tym samym: `Severities=Warn` rzuca błędem `setProperties`, a niewyzerowane ikony `Button` przeszły przez wszystkie kontrole techniczne i wyszły dopiero na zrzucie. Specyfikacja pisana „z głowy" powtarzała nazwy z PrimeNG dla Angulara, które w bibliotece Figmy brzmią inaczej.

**How to apply:** Zanim wpiszesz jakąkolwiek nazwę wariantu do briefu, zaimportuj zestaw (`importComponentSetByKeyAsync`) i odczytaj `componentPropertyDefinitions` — tam są realne `variantOptions` i `defaultValue`. Klucze zestawów: `Input` `5b87c9a31ec64347614d7876a206a0892294f3a6`, `Button` `e23d9796142f0b59895236395e395aeeb48748f1`, `Messages` `facfd69ceea67fed37b0265747e85fbbfc2e8204`, `Checkbox` `93ff8298203de06b2fb625c9af5598bdec76a2cd`. Powiązane: [[primeng-first-in-figma]], [[zebrani-figma-file-layout]], [[figma-green-audit-false-positives]].
