---
name: reference-figma-file
description: Figma file key + node IDs for TachoPing designs (Public/Buy screens)
metadata: 
  node_type: memory
  type: reference
  originSessionId: ce9bb0e8-30f8-4954-9dfe-d6e049478ce5
---

TachoPing Figma design file: key `aF4IGcuZGCT2rgdl1o9E7g`, name "TachoPing".
URL form: https://www.figma.com/design/aF4IGcuZGCT2rgdl1o9E7g/TachoPing?node-id=<id>

Public/Buy page = node `490:158` (canvas named "Public/Buy"). It holds the checkout/buy
screens as hand-built frames (HTML-like layer names: div.grid, div.card, div.pricebox,
div.vatbox, div.compare…), originally generated from the Angular code.

Naming on that page: "Buy · Desktop · S1…S7" and "Buy · Mobile · S1…S7" (form states),
plus "Buy · Desktop/Mobile · P1…P7" (payment result states). Desktop row at y≈2000,
mobile row at y≈3700.

Key frames: S1 = Default (Faktura OFF), S3/S4 = Faktura ON, S4 (`783:826`) = NIP poprawny
(tallest desktop screen). Grid columns are two `div.card` of 508px (left summary "1. Twoja
flota", right form "2. Dane i płatność").

Palette used in these mockups (for style-matched additions): card fill slate-50 #F8FAFC,
border slate-200 #E2E8F0 (1px, radius 8), label text slate-600 #475569 / slate-500 #64748B,
success green #10B981, navy total #334E68, danger #EF4444. Fonts: Inter Regular/Bold/Extra Bold.

**Owner/Settings page** = node `14:4653`. Canonical frames (after 2026-06-08 code-to-design sync to match the shipped IA): desktop "Ustawienia (one page…)" `65:11687` @(-984,-691) 1280-wide; "Ustawienia mobile one page" `1145:385` @(530,-691); bottom-sheets "Dane do faktury"(VAT) `1156:385`, "Zgody marketingowe"(consent) `1152:385` — both 375×812 = dimmed settings clone + bottom panel. Other 375×812 sheet specs on the page (Liczba pojazdów, Dane kontaktowe, Anulowanie subskrybcji, Usunięcie konta, Zmiana hasła) are designs for rows still "coming soon" in code — left untouched.

**Owner/subscriptionUpgrade modal** = node `814:14171` (modal „Dodaj pojazdy do subskrypcji" / rozszerzenie floty). Cel aktualizacji przy bugu #624 (dodanie sekcji „Dane do faktury" / `tp-buyer-identity-fields`, gdy konto nie ma kompletnych danych).

**FONT CAVEAT for use_figma on this file:** the mobile settings frames were imported with family **"42dot Sans", which is NOT loadable in the plugin env** (`loadFontAsync` throws) — so you cannot edit their text; rebuild in **Inter** instead (all Inter weights load fine). The **desktop** frame uses Inter natively → editable in place. Color variables live in one local collection **"Kolory systemowe"** (`VariableCollectionId:10:2425`, single "Mode 1"); full slate-50…800, navy-700/800, green/dark/light/50, red/dark all exist as vars — bind via `setBoundVariableForPaint`, don't hardcode. `node.vectorPaths` rejects SVG arc cmd `a`/`A` (use primitives).

**UPDATE 2026-06-17:** `get_metadata` (no nodeId) lists pages incl. `286:10980` "Backup" (catch-all working canvas, DOM-mirrored frame trees placed far-right), `81:1119/81:1654` Public Desktop/Mobile, and **`Owner/EventLog`** (the canonical event-log page). **Event-log canonical frames: desktop `1637:223` (1280×2056), mobile `1638:288` (375×1184)** — each = a chrome INSTANCE (`OwnerDesktopLayout`/`OwnerMobileLayout` = sidebar+topbar, KEEP) + a `"Content"` FRAME (desktop `1619:223`, mobile `1638:309`) holding the actual page body. On 2026-06-17 both Content bodies were **rebuilt to match the shipped FE redesign**: desktop = two-pane (rail filters+summary `event-log__layout`) + timeline feed with colored dots; mobile = wrapped filter chips + timeline feed (no rail). Removed the older design's search bar, left color stripes, category tag chips, IP-in-login. Built in Inter from `_variables.scss` hexes (tones: alert `#ef4444`, security `#3b82f6`, fleet green `#047857`/`#d1fae5`, billing navy `#334e68`, notif `#d38b11`/`#f59e0b`). A scratch copy on Backup (`1666:160`) was deleted. `generate_figma_design` tool is **NOT available** in this env → build full screens manually with `use_figma`. **`use_figma` parse gotcha (resolved):** Polish diacritics, middot `·`, em dash `—`, and curly quotes „ " in STRING LITERALS are all fine — an early `SyntaxError: expecting ';'` was not reproducible.

Related: [[project_przelewy24_integration]] (P24 Figma screens P1–P7 live here), [[project_settings_page_layout]], [[project_marketing_consent]], [[project_settings_billing_vat]].
