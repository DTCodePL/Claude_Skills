---
name: project_tiptap_editor_gotchas
description: Pułapki integracji @flogeez/angular-tiptap-editor v3 (Tiptap v3) w TachoPingFE
metadata: 
  node_type: memory
  type: reference
  originSessionId: 28648b43-8275-47c4-885a-9e7b4f23bd04
---

Edytor rich-text użyty w [[project_articles_system]]: `@flogeez/angular-tiptap-editor` v3 (wymaga Tiptap v3).

GOTCHA-e:
- **Pełny zestaw peer-deps trzeba doinstalować ręcznie** (.npmrc legacy-peer-deps=true nie dociąga peerów): `@tiptap/core @tiptap/pm @tiptap/starter-kit @tiptap/extensions @tiptap/extension-superscript @tiptap/extension-subscript @tiptap/extension-text-align @tiptap/extension-highlight @tiptap/extension-table @tiptap/extension-color @tiptap/extension-text-style @intevation/tiptap-extension-office-paste tippy.js @fontsource/material-symbols-outlined`. Brak któregokolwiek = błąd „module not found" przy buildzie.
- `provideAteEditor()` w `app.config.ts` (providers) — bezpieczne dla SSR (sideEffects:false; serwisy lazy).
- 2 CSS w angular.json `styles`: `@fontsource/material-symbols-outlined/index.css` + `@flogeez/angular-tiptap-editor/styles/index.css`.
- Komponent: `<angular-tiptap-editor [formControl]=... [config]=...>` (jest CVA — działa z reactive forms standalone, BEZ [formGroup]). Import `AngularTiptapEditorComponent`.
- **Upload obrazków NIE jest top-level** `uploadHandler` (mylące README) — jest w `config.imageUpload.handler` (typ `AteImageUploadConfig`). Handler `(ctx) => Observable<{src}>` (RxJS OK, nasza preferencja), `ctx.file` = File. My: POST /admin/articles/images (multipart 'file') → `map(r => ({src: r.url}))`.
- Treść tiptap „pusta" = `<p></p>` (niepuste!) → walidator wymaganej treści musi stripować tagi i sprawdzać czysty tekst (`nonEmptyHtmlValidator`).
- Edytor renderowany tylko w adminie (owner=RenderMode.Client) → brak problemu SSR z ProseMirror/DOM.
