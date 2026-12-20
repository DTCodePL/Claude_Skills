---
name: project_figma_landing_structure
description: "How the /public landing page is represented in the Figma file (capture frames, not DS components)"
metadata: 
  node_type: memory
  type: project
  originSessionId: 3299499f-45b2-4329-9604-610432274715
---

> AKTUALIZACJA 2026-06-21: pełen capture landingu (hero/penalties/how-it-works/pricing/faq) JUŻ NIE ISTNIEJE w pliku. Sprawdzone wszystkie 3 strony: `Layout/Public/Desktop` (`81:1119`) = tylko shell `PublicLayoutDesktop` (header+footer), `Layout/Public/Mobile` (`81:1654`) = tylko `PublicLayoutMobile` (warianty menu), `Backup` (`286:10980`) = stare mockupy auth/modali. Węzły `11:2577`/`810:4`/`178:4485` NIE istnieją. Sekcje hero/penalties (np. `.hero-sub-note`, `.countdown__unit`, `.penalty-card__org`) NIE są modelowane → zmiany kontrastu P5 (kontrast a11y, czerwiec 2026) nie miały czego aktualizować. Poniższy opis = stan historyczny.

Figma strona `Public/LandingPage` (id `11:2577`) w pliku [[reference_figma_file]] (`aF4IGcuZGCT2rgdl1o9E7g`) NIE jest zbudowana z komponentów design-systemu — to głównie **capture'y `generate_figma_design` z wdrożonej strony netlify** (`thriving-genie-0b161b.netlify.app`) + kilka ręcznych ramek stanów (K1a/K1b mockupy SMS/PWA/Dashboard, FAQ item HOVER/START/END, formularze).

Pełna strona istnieje w DWÓCH reprezentacjach, obie do aktualizacji przy zmianach treści:
- **Desktop**: `Frame 9` (`810:4`, 1280px) → capture `178:4484` → `section#kary` (`178:4485`), `section#faq` (`178:4938`).
- **Mobile 360px**: osobna ramka top-level capture `178:5094` → `section#kary` (`178:5095`), `section#faq` (`178:5541`).
- Dodatkowo ręczna ramka `Frame 6.4: Mobile FAQ 360px` (`169:4155`) pokazuje częściową listę FAQ (same pytania).

Karty kar to `div.stick-card` w `div.stick-grid`; flaga = `svg.flag-svg` z wektorami (Union Jack ma 9 vectorów — podmiana kraju = usuń wewn. „Frame" i `createNodeFromSvg` nowej flagi 52×34). FAQ w capturze pokazuje tylko pytania (akordeon zwinięty); nowy item = `clone()` ostatniego `div.faq-item` + append do `div.faq-list` + zmiana tekstu pytania. Teksty: font Inter (Bold/Semi Bold/Regular/Extra Bold/Italic) — ładuj `node.fontName` przed edycją. Zweryfikowane przy PBI #676 (korekta „Kary"+FAQ).
