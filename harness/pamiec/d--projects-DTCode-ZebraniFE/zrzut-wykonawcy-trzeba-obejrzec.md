---
name: zrzut-wykonawcy-trzeba-obejrzec
description: "Zrzut wymieniony w raporcie wykonawcy trzeba OBEJRZEĆ (i zmierzyć kluczowy element), nie wierzyć opisowi — PBI #2137 raport „potwierdzał” pusty arkusz"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 90c23609-ad80-40fe-845a-b3e8ce48cf59
  modified: 2026-09-22T23:08:43.165Z
---

PBI #2137 (2026-09-23): wykonawca W1 raportował stan `Scanning` na telefonie jako „potwierdzony zrzutami, brak migotania”. Zrzut `scanning-mobile-light.png` był **pustym białym arkuszem** z samym nagłówkiem — `zeb-qr-camera` miał wysokość 0 px (urwany łańcuch wysokości w arkuszu `BottomSheetDetent.Full`). Defekt głównego przepływu mobilnego wyszedł dopiero, gdy architekt sam złożył arkusz kontaktowy zrzutów i otworzył ten jeden obraz; recenzja Sol trafiła go niezależnie z kodu (P2).

**Why:** raport opisuje intencję wykonawcy, nie piksele; `innerText` panelu zawierał podpis i przycisk, więc „element jest w DOM” przechodziło, choć nic nie było widać. To samo co [[figma-render-nie-jest-dowodem]] i [[figma-green-audit-false-positives]], tylko po stronie aplikacji.

**How to apply:**
- Po etapie z zrzutami złóż arkusz kontaktowy (PIL, miniatury z podpisami) i otwórz go; stany kluczowe (główny przepływ, mobile) obejrzyj w pełnej rozdzielczości.
- W briefie wymagaj od wykonawcy: „każdy zrzut, na który się powołujesz, najpierw odczytaj jako obraz” oraz pomiaru `getBoundingClientRect()` elementu nośnego (wysokość podglądu kamery, `scrollWidth === clientWidth`), nie samej obecności w DOM.
- Playwright MCP zapisuje zrzuty wyłącznie w `ZebraniFE` i `ZebraniFE\.playwright-mcp` (poza tym „outside allowed roots”).
