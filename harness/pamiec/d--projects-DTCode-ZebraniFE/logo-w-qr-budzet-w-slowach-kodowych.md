---
name: logo-w-qr-budzet-w-slowach-kodowych
description: "Wielkość logo w środku kodu QR ogranicza liczba zniszczonych słów kodowych w NAJGORSZYM bloku RS, nie % powierzchni; v6-H na kuponie Zebrani — max 13×13 (7/14), 15×15 = 12/14, 19×19 nieczytelne"
metadata:
  node_type: memory
  type: project
  originSessionId: 9dbbc71f-0f65-4053-9433-9f36c8048def
  modified: 2026-09-25T17:35:10.625Z
---

Plakietka ze znakiem lokalu na kuponie QR (ZebraniBE, `ReceiptCouponLayout.BadgeMaxFraction`, PBI #2273) — pomiar 2026-09-25, symbol v6-H (41×41, 4 bloki RS po 43 słowa, t = 14 na blok), moduły pod plakietką usuwane:

| plakietka | % pow. | słowa zniszczone w najgorszym bloku | ZXing czysty render |
|---|---|---|---|
| 9 | 4,8 | 5 | OK |
| 13 (wybrane) | 10,1 | 7 | OK |
| 15 | 13,4 | 12 (bloki nierówno: 8/12/8/8) | OK |
| 17 | 17,2 | 14 | OK — zero zapasu |
| 19+ | 21,5+ | 15+ | 0 odczytów |

Przesunięcie plakietki o 1 moduł nie zmniejsza maksimum. Inny rodzaj kodu nie pomaga (H ≈ 30% w każdej wersji; Data Matrix/Aztec nie otwierają adresu w każdym aparacie, Aztec ma wzór w środku).

**Why:** właściciel produktu poprosił o logo „4×” — 4× w boku jest geometrycznie niemożliwe, a „% powierzchni wobec 30% odzysku H” (stare uzasadnienie w DEC) przeszacowuje zapas, bo placement rozkłada słowa nierówno między bloki. Zielona bramka ZXing na czystym renderze przepuszcza też 17×17, które nie ma żadnego zapasu na druk.

**How to apply:** przy każdej zmianie rozmiaru plakietki, wersji symbolu albo poziomu korekcji licz zniszczone słowa per blok z placementem ISO 18004 (zygzak od prawego dolnego rogu, przeplot bloków, pominięte wzory stałe) — skrypt ~60 linii w Pythonie, sprawdzenie: 1383 moduły danych = 172×8 + 7 bitów reszty dla v6. Rozmiar plakietki zmienia się szybko przez `BadgeMaxFraction` + bramkę `ReceiptCouponPdfReadabilityTests` z `ZEBRANI_COUPON_PDF_OUT` (PDF-y do oględzin). Decyzja: DEC-KUPON-QR-W-RAMCE-MARKI, rewizja pkt 9 i 11. Powiązane: [[qr-pojemnosc-to-nie-slowa-kodowe]], [[questpdf-pulapki-fontu-i-rozstrzelenia]].
