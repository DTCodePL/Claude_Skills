---
name: figma-idea-dialogs-frames
description: Figma frames added for idea details modal + cost-warning confirm + card subtitle/info button (JournalDetails page)
metadata: 
  node_type: memory
  type: project
  originSessionId: 13c24880-e0cf-42ca-ab86-2d279e43cfe7
---

Mirror do Figmy dla zmian UI pomysłów (plik UstawoŻerca `NF2sMo5czLt2RCVpVHDDnb`, strona **Logged/JournalDetails = 62:265**, w wolnym miejscu przy x≈5620):

- **Modal „Dokładniejsza analiza (koszt)"** — node **350:1008** (~480×285) at (5620,0). Ostrzeżenie o koszcie (Opus): czerwony trójkąt, treść + pogrubione „Wygenerować teraz?", stopka Anuluj (Secondary) + „Tak, generuj" (Danger). Odpowiada `NotificationService.confirm(danger)` w kodzie.
- **Modal „Szczegóły pomysłu" — DESKTOP** — node **352:1016** (640px, auto-height) at (5620,360). AKTUALNY układ (po redesignie 2026-07-06, zsynchronizowany z kodem `ActIdeaDetailsDialog`): nagłówek = tytuł + ikona kopiuj + „✕"; **Meta = pasek metadanych PEŁNEJ SZEROKOŚCI** na górze (Dopasowanie pill „Średnie" amber + Spełnione kryteria chipy + Artykuły źródłowe chipy + „✓ Analiza gotowa"); dalej **Masonry** = `row` (Opis pomysłu | Dlaczego ta kategoria — dwa kafle 2-up) + **Szczegółowa analiza PEŁNEJ SZEROKOŚCI** (stan wyników: OPUS + CZYM SIĘ ZAJMUJE/NA CZYM ZAROBIĆ/RYZYKA/DLACZEGO TEN POZIOM) + **Analiza zewnętrzna PEŁNEJ SZEROKOŚCI** (stan pusty: textarea + „Zapisz analizę"); stopka z dzielnikiem + przyciski decyzji. NIE jest już 2-kolumnowy (dawny prawy panel metadanych → pasek na górze; długie analizy → pełna szerokość, bez pustej kolumny obok). Warstwy nazwane jak klasy w kodzie (`Meta`/`Masonry`/`row`).
- **Modal „Szczegóły pomysłu" — MOBILE** — node **411:2** (400px bottom-sheet, radius top 16) at (6360,360). AKTUALNY układ (parytet z desktopem, zsynchronizowany 2026-07-06). Stack: nagłówek (tytuł + kopiuj + „✕") → **karta metadanych** (Dopasowanie/kryteria/artykuły + „✓ Analiza gotowa", grupy w kolumnie) → **kafle** Opis pomysłu + Dlaczego ta kategoria (stackowane) → **Szczegółowa analiza** (wyniki: sparkle+OPUS + sekcje) → **Analiza zewnętrzna (MD)** w stanie WYRENDEROWANYM (podgląd read-only: tytuł, pogrubiony werdykt „ZBADAĆ DALEJ…", nagłówek, akapit, lista + przycisk „Edytuj / zamień") → stopka z dzielnikiem + „Cofnij decyzję" (full-width). Desktop (352:1016) pokazuje analizę zewnętrzną w stanie PUSTYM (textarea + „Zapisz analizę"), mobile w stanie WYRENDEROWANYM — razem dokumentują oba stany paste-MD.
- **Karta pomysłu (Hit)** — reprezentatywnie zaktualizowana pierwsza karta na „W recenzji" (Hit **135:359**): lewy tekst = tytuł (bold) + 1-liniowy urwany podtytuł (col **356:1030**); do grupy akcji dołożony przycisk „Szczegóły" (info-circle) jako pierwszy (**356:1033**), grupa 140→188. Pozostałe karty (inne frame'y desktop/mobile) do dociągnięcia analogicznie.

Użyto DS „Primeng Design system": Button set key `5ae6a3ab0705345049e39c2ee2e91c0a50abcf86` (label = zagnieżdżony text, brak prop; ikony przez Pre-Icon/Post-Icon bool), Tag set key `a26f2cbb209dbbe2d06d157ee238f23d628a957d`. Paleta slate (#1e293b/#334155/#64748b/#e2e8f0), Inter — spójnie z [[pbi-1099-figma-delete-dialog-frame]]. Reguła [[ux-changes-update-figma]] + [[figma-reuse-layout-component]]. Koordynacja Figma z Piotrem.
