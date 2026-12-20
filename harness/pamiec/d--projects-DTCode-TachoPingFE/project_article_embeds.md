---
name: project_article_embeds
description: Mechanizm osadzania komponentów Angulara (kalkulatorów) w treści artykułu + atrapa demo; picker w adminie; Figma zaktualizowana
metadata: 
  node_type: memory
  type: project
  originSessionId: c62b8305-6d9a-41ac-8e36-c3dc73f72eca
---

Reużywalny mechanizm osadzania interaktywnych komponentów Angulara w treści artykułu ([[project_articles_system]]). NIE zacommitowane (8 zmienionych + 2 nowe katalogi).

**Dlaczego nie custom-element:** treść renderuje się przez `[innerHTML]` (Angular NIE kompiluje takiego HTML), a sanitizer (Bug #875, zweryfikowane w źródle `_debug_node-chunk.mjs`) usuwa custom-elementy, `data-*` i nawet `id` — przeżywa tylko standardowy element z `class`. Stąd marker klasowy + dynamiczny montaż.

**Architektura (3 warstwy):**
- Katalog `src/app/shared/article-embeds/` — `ARTICLE_EMBED_CATALOG` (key+labelKey+descriptionKey, BEZ komponentów) + `ARTICLE_EMBED_KEYS`. Jedno źródło „co istnieje" dla pickera admina i whitelisty.
- Rejestr `src/app/public/article-embeds/` — `ARTICLE_EMBED_DEFINITIONS` (key→komponent; jedyny import klas, leniwy w chunku article-detail), `injectEmbedMarkers(html, keys)` (token `{{calc:KEY}}` → `<span class="tp-embed tp-embed--KEY">`, tylko whitelist), `ArticleEmbedService.mount/clear` (createComponent wzorem QrPdfService, browser-only), atrapa `ArticleEmbedDemo` (termin nast. odczytu z `TachographRulesService`), README.
- `article-detail.ts`: `safeContent` po `sanitize` woła `injectEmbedMarkers`; `afterRenderEffect` montuje po hydratacji + `DestroyRef` sprząta. (Odszedłem od tokenu DI/providera trasy z planu — rejestr importowany wprost przez leniwy ArticleDetail = DI-poprawne + lazy.)

**Picker admina:** `article-form.ts/html` — `<select>` „Wstaw kalkulator" pod edytorem; `viewChild(AngularTiptapEditorComponent).getEditor().chain().focus().insertContent('{{calc:KEY}}').run()` (tylko aktywny język jest w DOM). Dodanie kolejnego kalkulatora = komponent → wpis do rejestru → wpis do katalogu → i18n.

**Weryfikacja:** Playwright (FE mock fetch — UWAGA: `FetchBackend.fetchImpl=(...a)=>globalThis.fetch(...a)` czyta globalThis w czasie wywołania, więc patch `window.fetch` działa, ale request musi iść PO patchu → nawigacja SPA, nie reload): token→komponent OK, nieznany token=tekst, AXE 0 (poprawione kontrasty: badge upcoming=`$amber-light`+`$slate-800`, disclaimer=`$slate-500`). Admin picker tylko kompilacja (BE auth lokalnie down).

**Figma** (key aF4IGcuZGCT2rgdl1o9E7g) — zaktualizowane: Public/ArticleDetails desktop `1790:233` + mobile `1791:25400` (karta kalkulatora przed końcowym CTA); Owner/Articles formularze add/edit × desktop (FormLeft `1796:308`/`1800:321`) + mobile (content `1803:425`/`1805:425`) = picker pod edytorem. Kontenery to auto-layout (huguj); ekrany desktop mają stałą wysokość + clipsContent → trzeba było je wydłużyć.
