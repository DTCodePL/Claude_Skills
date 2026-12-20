---
name: project_article_typography_global
description: Typografia treści artykułu jest GLOBALNA (mixin) — public + edytor WYSIWYG; bug
metadata: 
  node_type: memory
  type: project
  originSessionId: d4df6d2b-9cbb-4879-b2a3-edb5bbadb8ba
---

Typografia treści artykułu mieszka w **`src/scss/_article-typography.scss`** (`@mixin article-typography`) i jest stosowana **globalnie w `src/styles.scss`**, NIE w SCSS komponentu:
- `.article__content { @include … }` — strona publiczna ([[project_articles_system]]).
- `angular-tiptap-editor.field__editor.field__editor .ProseMirror { @include … }` — edytor WYSIWYG (podgląd autora = wygląd czytelnika).

**Dlaczego globalnie (nie w komponencie):** treść trafia do `.article__content` przez `[innerHTML]` (runtime), a enkapsulacja emulowana Angulara dopisuje `_ngcontent` tylko do statycznego szablonu → selektory potomne (`h2`, `blockquote`, `p`…) w SCSS komponentu **nie dosięgają wstrzykniętego HTML** (cicho nie działają). Reguła globalna działa.

**Edytor `@flogeez/angular-tiptap-editor`:** ma WŁASNE, enkapsulowane reguły `.ProseMirror[_ngcontent]` (np. `h2{font-size:1.5em}` → specyficzność 0,3,1; bazowy kolor/line-height z custom properties `--ate-*` na `:host`), wstrzykiwane do <head> PO bundlu. Dlatego override wymaga **wyższej specyficzności** (tag hosta + podwojona klasa `…field__editor.field__editor .ProseMirror`), nie `!important`.

Wzorzec docelowy = zatwierdzony szablon HTML: Inter, nagłówki `$navy-700` 700, lead = pierwszy akapit (1.2rem/500/navy; treść z DB owija lead w `<strong>` → neutralizować), blockquote w ramce (`$slate-50` tło, `$slate-300` belka, italic, radius 0 8px 8px 0), line-height 1.75, li 0.45rem, strong `$slate-800`.

Data publikacji w hero: długi format przez `Intl.DateTimeFormat(locale, …)` (projekt NIE rejestruje `registerLocaleData`/`LOCALE_ID`, więc `DatePipe` dałby angielskie miesiące).
