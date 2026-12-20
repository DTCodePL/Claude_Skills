---
name: pasek-poziomu-zawsze-zeb-level-track
description: "Każdy postęp poziomu w produkcie to instancja `zeb-level-track` W NATYWNEJ SKALI (0,5 rem) pod etykietą — nigdy własny pasek i nigdy tor rozciągnięty jako tło chipa z tekstem na nim; właściciel produktu odrzucił oba (2026-09-21, dwa razy tego samego dnia)"
metadata:
  node_type: memory
  type: feedback
  originSessionId: b504c37d-d5ce-48e2-962a-aaca89db395c
  modified: 2026-09-21T21:31:16.454Z
---

Widok „Klienci” właściciela (Feature #1573, 2026-09-21) przeszedł przez DWA odrzucenia chipa
poziomu tego samego dnia:

1. Własny, płaski pasek (`__track`/`__fill` w komponencie) — „jak jest pasek z poziomami, to
   musi odpowiadać wyglądowi i animacjom z kart programów klienta — brakuje stripped,
   animacji i w ogóle wszystkiego”. Poprawka F11: tor = `zeb-level-track`.
2. Ta sama anatomia rozciągnięta 4× jako tło pigułki 2 rem z tekstem NA wypełnieniu
   (`stretch`, `text-shadow` 8-kierunkowy dla kontrastu) — „wygląda jak zrobione w photoshop
   przez 12-latka”. Research UI/UX 2026 (Codex Terra) + poprawka F12: **compact meter** —
   linia etykiety (kropka 0,5 rem w kolorze poziomu z obrysem i poświatą jak tor + nazwa
   w `--zeb-text` semibold + meta w `--zeb-text-muted` po prawej), pod nią `zeb-level-track`
   w natywnej skali na pełną szerokość; `role="progressbar"` na torze, host bez ARIA.

**Why:** jednorodność języka wizualnego jest wymaganiem, ale spójność to TA SAMA SKALA
i te same proporcje, nie ten sam komponent rozciągnięty: refleks na 2 rem czyta się jako
połysk guzika, krata 1,5 rem na 2 rem jako taśma ostrzegawcza, a tekst na animowanym
wypełnieniu wymusza hacki kontrastowe. Kolor poziomu (35 dowolnych barw z bazy) ma być
akcentem (kropka, wypełnienie toru), nigdy tłem pod tekstem — wtedy kontrast tekstu nie
zależy od danych ani od fazy animacji.

**How to apply:** w każdym briefie, gdzie pojawia się postęp poziomu, wskazuj wprost
`zeb-level-track` BEZ modyfikatorów rozmiaru, pod etykietą, i zapisz „tekst nigdy nie leży
na torze”. Odmianę tła toru wybiera MOTYW (`trackLightColor` w Light, `trackDarkColor`
w Dark — zmienne CSS na hoście + `:host-context(.app-dark)`), poniżej chromy C*ab 4 tor
neutralny (`--zeb-border`), bez `trackFallbackColor`. Żądaj dowodu parytetu: odczyt
`animationName` na `zeb-level-track .zeb-loyalty-card-preview__track`/`__track-fill`
(UWAGA: host `<zeb-level-track>` też nosi klasę `__track` — celuj w potomka) w nowym
miejscu i na karcie klienta, plus dwa zrzuty w odstępie sekundy. To samo dotyczy rzędu
pieczątek (`zeb-stamp-row`) — nigdy własne kółka. Dokument `UI-WLASCICIEL-KLIENCI`
§ „Komórka «Poziom»” i `AT-SLOWNIK-POZIOMOW-KARTY` l. 27–28 opisują stan po rewizji
2026-09-21 — makiety `Zebrani/LevelCell` (`1397:2546`) też.
Pokrewne: [[zebrani-fe-primeng-first-minimal-custom-css]], [[zebrani-rzad-pieczatek-na-mobile]],
[[brief-nie-awansuj-jednego-pomiaru-na-regule]].
