---
name: domsztuki-deploy
description: "Wdrożenie DomSztukiFE — domena domsztukikoszalin.pl (Cloudflare → Cytrus → srv68:40011, Mikrus norbert157), sekrety/zmienne GH, klucz SSH, www niepodpięte"
metadata:
  node_type: memory
  type: project
  originSessionId: 19a766ad-5ab4-46d2-8646-b758f8bfde76
  modified: 2026-09-25T12:41:06.774Z
---

Od 2026-09-25 strona Dom Sztuki stoi na **`http://srv68.mikr.us:40011`** — Mikrus `norbert157` (srv68), wskazany przez użytkownika („to powinno być wystawione pod srv68.mikr.us:40011”); pierwsze wdrożenie na `jan211`/srv37 było pomyłką i zostało posprzątane. Workflow `.github/workflows/deploy.yml`: ręcznie (`gh workflow run deploy.yml --ref main`) albo codziennie 04:30 UTC; obraz `ghcr.io/dtcodepl/domsztukife:prod`, kontener `domsztukife` (nginx, 8080 → `FE_PORT`).

Repo `DTCodePL/DomSztukiFE`: zmienne `MIKRUS_HOST=srv68.mikr.us`, `FE_PORT=40011`, `SITE_URL=https://domsztukikoszalin.pl` (od 2026-09-25, Q-12; trafia do kanonicznego, sitemap, OG — ta sama wartość jest w `environment.prod.ts`, trzymaj obie zgodne); sekrety `MIKRUS_SSH_PORT=10157`, `MIKRUS_SSH_USER=root`, `MIKRUS_SSH_KEY` (osobny klucz ed25519 z komentarzem `github-actions-domsztukife-deploy` w `/root/.ssh/authorized_keys` na norbert157; lokalnej kopii nie ma — przy zmianie serwera generuj nowy), `PRIMEUI_LICENSE_KEY` (z `.env.local`). `INSTAGRAM_FEED_URL` nieustawiony — sekcja Instagrama ukryta do czasu adresu feedu Behold.

**Domena (2026-09-25):** DNS w Cloudflare użytkownika (NS `hans`/`zariyah.ns.cloudflare.com`, rekordy proxied) → Cytrus Mikrusa → srv68:40011. W Cytrusie podpięty tylko apex `domsztukikoszalin.pl`; `www.` zwraca stronę zastępczą Cytrusa („CYTR.US”) — przez to podgląd linku w WhatsAppie był pusty. Naprawa leży po stronie użytkownika: reguła przekierowania www → apex w Cloudflare albo dopięcie `www` w panelu Mikrusa (MCP Mikrusa nie ma narzędzia do domen). `http://` nie przekierowuje na `https://` (Cloudflare „Always Use HTTPS” wyłączone).

**Cloudflare Email Address Obfuscation musi być wyłączone** (Scrape Shield / Security → Settings). Włączone przepisuje prerenderowany HTML (`<span class="__cf_email__">`), a hydracja Angulara przypina interpolację `{{ email }}` do pustego węzła tekstowego obok odkodowanego — adres wyświetla się dwa razy (stopka na każdej trasie, 2× na `/kontakt`; zgłoszone 2026-09-25). Każda funkcja CDN zmieniająca DOM (Rocket Loader, minifikacja HTML) psuje hydrację tak samo.

**Why:** inne repo DTCode (DTCodeFE, Ustawożerca, Zebrani) mają inne nazwy (`MIKRUS_SSH_HOST`, logowanie hasłem) i stoją na jan211 — łatwo pomylić serwer i konwencję.

**How to apply:** przy wdrożeniu/zmianie domeny zmieniaj tylko zmienne tego repo; nie ruszaj kontenerów innych projektów na norbert157 (TachoPing prod: 40456/40457). Powiązane: [[domsztuki-redesign-2026-09]], [[push-bez-pbi]].
