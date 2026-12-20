---
name: project-panel-inner-scroll-container
description: "Owner panel scrolls inner .owner-layout__main container, not the window — window-level scroll fixes don't apply to the panel"
metadata: 
  node_type: memory
  type: project
  originSessionId: 8590f2cf-90d5-4bfc-bf46-8dc71e76e1d1
---

The **owner panel** (`OwnerModule`, [owner-module.html](src/app/owner/owner-module.html)) scrolls an **inner container** `<main class="owner-layout__main">`, NOT the window — in the panel `window`/`document` does not scroll at all. The driver area similarly uses per-component `overflow-y: auto` containers.

**Consequence:** any window-level scroll mechanism (Angular router `withInMemoryScrolling({ scrollPositionRestoration: 'top' })`, `ViewportScroller`, `window.scrollTo`) affects only the **public** pages (which scroll the window) and has **no effect inside the panel**. Bug #460 needed two separate fixes: `withInMemoryScrolling` in [app.config.ts](src/app/app.config.ts) for public, plus a manual `scrollTop` reset of `.owner-layout__main` for the panel.

**Reliable trigger for panel scroll-reset:** bind `(activate)` on the panel `router-outlet` and reset the container in the handler — NOT a `NavigationEnd` subscription in the constructor. The `NavigationEnd` + `viewChild()` constructor approach silently failed (the scroll never moved) because of a viewChild-resolution timing race; the template-bound `(activate)` event fires at the right moment and works. Guard the DOM call with `isPlatformBrowser` for SSR.

Related: [[project-prerender-client-state-flash]].
