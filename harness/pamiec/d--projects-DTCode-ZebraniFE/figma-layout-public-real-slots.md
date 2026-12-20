---
name: figma-layout-public-real-slots
description: "Layout/Public/Desktop i Mobile mają od 2026-08-04 prawdziwe sloty (SlotNode) — ekran jest instancją layoutu, nie ręcznym składem nagłówka i stopki"
metadata: 
  node_type: memory
  type: project
  originSessionId: 91f97195-4a31-4776-bd1d-a438acd56c24
  modified: 2026-08-04T22:21:57.298Z
---

**Od 2026-08-04 `Layout/Public/Desktop` (`62:2057`) i `Layout/Public/Mobile` (`161:3630`) mają prawdziwy slot treści** — węzeł typu `SLOT` o nazwie `Treść`, po jednej właściwości na zestaw (`Treść#401:17` desktop, `Treść#401:289` mobile). Wszystkie 32 warianty mają też `primaryAxisSizingMode = AUTO` i `clipsContent = false`.

**Nowy widok buduje się tak:** instancja właściwego wariantu (`Page=None, Theme=…, Auth=Guest`), `setExplicitVariableModeForCollection` na motyw, a własne ciało strony **wkłada się do slotu** przez `slot.appendChild(body)`. Ekran jest wtedy `INSTANCE`, nie `FRAME`.

**Why:** Wcześniej „slot" był zwykłą ramką z napisem, zestaw nie wystawiał żadnej właściwości `INSTANCE_SWAP` ani `SLOT`, a warianty miały sztywne `960px` z `clipsContent`. Nic nie dało się do nich włożyć (`Cannot move node. New parent is an instance`), więc `Public/Login` i `Public/Register` składały ekran ręcznie z instancji nagłówka i stopki, omijając komponent. Damian słusznie uznał, że slot, którego nie da się wypełnić, to wada komponentu, a nie powód do obchodzenia go.

**Druga pułapka, znaleziona po migracji:** warianty `Layout/Public/Mobile` **nie miały własnego wypełnienia** (`fills: []`), w przeciwieństwie do desktopowych. Dopóki nikt nie instancjonował layoutu, brak był niewidoczny — ekrany mobilne były zwykłymi ramkami z własnym tłem. Po migracji tło ma pochodzić z wariantu, więc body zrobiło się przezroczyste w obu motywach. Naprawione 2026-08-04: wszystkie 16 wariantów mobilnych dostało `content/background` związane zmienną. **Po każdej zmianie w layoucie sprawdź `fills` na wariancie, nie tylko na slocie** — to dwa różne miejsca i oba potrafią być puste.

**Korekta API 2026-08-05: `figma.createSlot()` już nie istnieje** — rzuca `no such property`, a sam `figma` blokuje nawet `typeof` na nieznanej właściwości (probuj przez `try/catch`). Slot robi się dwuetapowo (stan na 2026-08-05): `const key = component.addComponentProperty('Treść', 'SLOT', '')`, potem **sklonuj istniejący węzeł `SLOT`** (np. `401:1877`) i przepnij go `clone.componentPropertyReferences = { slotContentId: key }`. Klonowanie komponentu ze slotem do 16 wariantów **nie** tworzy 16 właściwości — po `combineAsVariants` zostaje jedna.

**How to apply:** Nie składaj już ekranu z osobnych instancji `Layout/Public/*/Header` i `Footer` — to wzorzec sprzed naprawy. `INSTANCE_SWAP` też tu nie jest właściwy: przyjmuje **identyfikator węzła, nie klucz**, i pozwala tylko podmienić komponent, a nie wstawić dowolną treść. Dwie pułapki migracji 2026-08-04 (API już nie istnieje — patrz Korekta API 2026-08-05 wyżej): `createSlot()` wywołany na każdym wariancie **tworzył osobną właściwość** (trzeba przepiąć `componentPropertyReferences.slotContentId` na jedną kanoniczną i skasować duplikaty z poziomu **zestawu**, bo z wariantu się nie da), oraz `createSlot()` dawał **białe wypełnienie** — patrz [[figma-autolayout-default-white-fill]].

**Stan pliku:** wszystkie 16 ekranów — `Login`, `Register`, `ForgotPassword`, `ResetPassword`, po cztery na stronę — stoi na tym wzorcu. **Nie ma już w pliku ekranu składanego ręcznie**; jeśli natrafisz na `FRAME` z osobnymi instancjami nagłówka i stopki, to regres, nie konwencja. Migracja zachowała wysokości co do piksela (1009 / 1445 logowanie, 1202 / 1758 rejestracja), co jest dobrym testem: jeśli po przeniesieniu ekranu wysokość się zmienia, coś jest nie tak z `layoutSizingHorizontal` ciała albo z trybem zmiennych na instancji.

Powiązane: [[figma-views-start-from-layout-instance]], [[zebrani-figma-file-layout]].
