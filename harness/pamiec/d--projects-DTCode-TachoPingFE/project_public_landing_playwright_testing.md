---
name: project-public-landing-playwright-testing
description: How to test the public landing page (/public) with Playwright — logged-out state + bringToFront for rAF scrolls
metadata: 
  node_type: memory
  type: project
  originSessionId: 6ddf0184-6d64-47fa-b5de-87afde6965da
---

Testing the public landing page (`/public`) via Playwright MCP has two non-obvious gotchas:

1. **Must be logged out.** The landing route (`path: ''` under `public`) is behind `noAuthGuard` — a logged-in session (cookie-based, `auth.me()` sets `currentUser`) redirects `/public` → `/owner/dashboard`. The dev browser usually has a live session. Clear it first:
   `await page.context().clearCookies(); localStorage.clear(); sessionStorage.clear();` then `goto('/public')`. (Auth cookie is HttpOnly, so JS `document.cookie` can't clear it — use `context().clearCookies()`.) This only logs out the Playwright browser, not the user's real session.

2. **`requestAnimationFrame`-wrapped scrolls need `page.bringToFront()`.** The header's `scrollToSection` defers the actual `scrollIntoView` inside `requestAnimationFrame`. If the Playwright page isn't foregrounded, rAF is throttled/paused and the scroll silently never happens — looks like a broken fix when it's a test artifact. Call `page.bringToFront()` before clicking.

3. Global `scroll-behavior: smooth` is active (Bootstrap `$enable-smooth-scroll` default on `:root`). So `window.scrollTo(0,0)` between assertions is itself animated — use `window.scrollTo({top:0, behavior:'instant'})` for instant resets, and wait ~1.5s after a nav click for the smooth scroll to settle.

Section ids on the landing: `penalties`, `how-it-works`, `pricing`, `faq`, `trial` (final-cta), plus `hero`. Sticky header ≈64px desktop / ≈61px mobile; sections carry `scroll-margin-top: 5rem` (see [[project-panel-inner-scroll-container]] for the owner-panel scroll quirk, which is different — public landing scrolls the window).
