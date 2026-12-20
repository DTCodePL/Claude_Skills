---
name: questpdf-pulapki-fontu-i-rozstrzelenia
description: "QuestPDF (ZebraniBE, PDF kuponów): font zmienny renderuje się jako Light, LetterSpacing to ułamek rozmiaru, SVG QR z pojedynczych modułów puchnie do 47 MB"
metadata: 
  node_type: memory
  type: project
  originSessionId: 79a8c33f-8273-443c-ac26-bbe05f57a0ab
  modified: 2026-09-23T18:30:35.107Z
---

Zmierzone 2026-09-14 przy PDF kuponów (`Features/ReceiptCodes/Infrastructure/Pdf/`):

1. **Zmienny TTF (`Figtree[wght].ttf`) osadza się jako `Figtree-Light`** — Skia w QuestPDF bierze
   domyślną instancję (wght 300) i ignoruje `.Bold()`/`.SemiBold()`. Dowód w bajtach PDF
   (`grep -a Figtree-`). Rozwiązanie: statyczne instancje `Figtree-Regular/SemiBold/Bold.ttf`
   rejestrowane pętlą; test asertuje `Figtree-Bold` i brak `Figtree-Light` w bajtach.
2. **`LetterSpacing(1)` = 100 % rozmiaru fontu**, nie 1 pt — kod `XXX-XXX-XXX` rozjeżdżał się na dwie
   linie. Właściwe jest ~`0.08f`.
3. **QR jako SVG moduł-po-module** (`M x y h1v1h-1z` na każdy ciemny moduł) dało 47 MB dla 10 000
   kuponów mimo kompresji Flate; scalenie poziomych przebiegów w jeden prostokąt → 32 MB i 12 s → 10 s.
   Dalsze zbijanie wymaga krótszej treści QR (mniejsza wersja kodu), nie kompresji.
4. Spark pisał kod QuestPDF bez SDK: nazwy, których nie ma w 2026.9.0 (`Unit.Millimetre`, element
   `Canvas`), i `Unit` kolidujące z `MediatR.Unit` — sprawdzaj API w paczce, nie w pamięci modelu.
5. **`QuestPDF.xml` zawiera tylko UDOKUMENTOWANE składowe** (2026-09-23, PBI #2273): zwiadowca czytający
   XML zameldował „NOT FOUND” dla `LetterSpacing`, `Width`, `Layers`, `TranslateX`, choć kod repo ich
   używa. Istnienie sprawdzaj w metadanych DLL (`grep -a -c <Nazwa> QuestPDF.dll` w
   `~/.nuget/packages/questpdf/<wersja>/lib/net8.0/`), sygnatury bierz z XML
   (`grep -o 'name="M:[^"]*<Nazwa>[^"]*"' QuestPDF.xml`). Potwierdzone w 2026.9.0: `Lazy`/`LazyWithCache`
   (leniwa treść stron dużych dokumentów), `DynamicContext.CreateElement(...).Size` (pomiar tekstu),
   `TextDescriptor.ClampLines(int, string)`, `SvgImage.FromText`, `ImageDescriptor.UseOriginalImage(bool)`,
   `ScaleToFit`, `Unconstrained`, `CornerRadius(float, Unit)`; `ImageRasterDpi` domyślnie 288.
6. **Kolejność rysowania decyduje o rozmiarze PDF** (2026-09-23, PBI #2273): Skia zapisuje treść strony
   jednym strumieniem Flate z oknem LZ77 32 KB. Kupon = kropki QR ~27 KB + logotyp wektorowy ~9 KB + linie
   cięcia ~7 KB surowo — przy rysowaniu kupon po kuponie kolejna kopia logotypu nie widzi poprzedniej:
   strona 553 KB → 147 KB, 10 000 kuponów = 134,7 MB. Ta sama treść w kolejności „powtarzalne elementy
   wszystkich 12 kuponów, potem unikalne” → 45,6 KB/stronę (symulacja zlib na treści z `pymupdf`).
   Diagnoza: `page.read_contents()`, podział na bloki `q…Q`, `zlib.compress` grup osobno i razem.
   Dodatkowo: Skia pisze liczby z 8–9 cyframi (`8.5100002` — float32), `LineDashPattern` rysuje każdą
   kreskę linii przerywanej jako osobny wypełniony czworokąt, a `Lazy` składa treść w obu przebiegach
   QuestPDF (układ + rysowanie) — praca na element liczy się podwójnie.

7. **`DocumentSettings.CompressDocument` jest w QuestPDF 2026.9.0 DOMYŚLNIE `true`** (dekompilacja:
   `DocumentSettings.Default`, ustawiany przez `Document.Create` przed jakimkolwiek `WithSettings`) —
   rekompresja przez natywny qpdf działa od zawsze; jawne `true` nie zmieniło ani bajtu (10 000 kuponów:
   67 680 189 B w obu wariantach). Brak `/ObjStm` w PDF i niski poziom deflate strumieni Skii NIE są
   dowodem, że jest wyłączona — moja przesłanka z briefu P3 była błędna. Realne dźwignie rozmiaru:
   kolejność warstw pod okno Flate (134,7 → 68,8 MB) i CAŁKOWITE współrzędne w SVG (moduł = 16 jednostek,
   kropka `M136 72h1` zamiast `M8.5100002 4.5h0.01`: 67,7 → 60,9 MB).

8. **Tekst w polu o stałej wysokości zawija się i GUBI resztę bez błędu** (2026-09-23, bramka Astry,
   PBI #2273): kod `WWW-WWW-WWW` (Figtree Bold 14 pt + rozstrzelenie = 52,2 mm) w pasie 45,1 mm wydrukował
   się jako `WWW-WWW-`. Każdy tekst w polu `Width`/`Height` sprawdzaj dla NAJSZERSZEJ treści, jaką domena
   dopuszcza (najszersze glify alfabetu: `W` 13,79 pt, `M` 12,0 pt przy 14 pt), a nie dla przykładowej —
   pomiar: `pymupdf.Font(fontfile=…).text_length(tekst, fontsize=…)` + `n × rozstrzelenie × rozmiar`.

**Why:** żaden z tych defektów nie wyszedł w testach jednostkowych (PDF „się generował”) — wyszły
dopiero po rasteryzacji strony (`pymupdf` jest w systemowym Pythonie: `page.get_pixmap(dpi=110).save()`)
i po grepie bajtów.

**How to apply:** po każdej zmianie renderera obejrzyj stronę 1 jako PNG i sprawdź nazwy fontów
w bajtach; nie ufaj, że „test przeszedł”. Powiązane: [[spark-nie-zbuduje-dotnet-w-wsl]],
[[figma-render-nie-jest-dowodem]].
