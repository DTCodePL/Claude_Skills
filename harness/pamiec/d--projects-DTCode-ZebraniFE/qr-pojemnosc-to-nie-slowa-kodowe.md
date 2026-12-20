---
name: qr-pojemnosc-to-nie-slowa-kodowe
description: "Pojemność symbolu QR podawana w dokumentach bywa liczbą słów kodowych danych, nie bajtów treści (v6-H: 60 słów, 58 B); GUID w JSON przez System.Text.Json tylko w zapisie D"
metadata:
  node_type: memory
  type: reference
  originSessionId: 0f8d0494-5eeb-4291-b1eb-e68ea334a75c
  modified: 2026-09-23T15:22:17.753Z
---

Dwie pułapki wykryte przy planowaniu PBI #2273 (kupon QR w ramce marki, 2026-09-23):

1. **„Pojemność wersji 6 przy korekcji H: 60 bajtów”** stało w zatwierdzonej decyzji
   `DEC-KUPON-QR-W-RAMCE-MARKI` i w PBI. 60 to liczba **słów kodowych danych**; w trybie bajtowym
   (URL małymi literami — tryb alfanumeryczny wymaga wielkich liter) mieści się **58 bajtów treści**
   (4 bity trybu + 8 bitów licznika dla wersji 1–9). ISO/IEC 18004 tab. 7, tryb bajtowy przy H:
   v5 = 44, v6 = 58, v7 = 64. Adres pre-prod `https://pre.zebrani.pl/k/` + 32 znaki = 57 B — **1 bajt
   zapasu**. **QRCoder 1.8 OPTYMALIZUJE SEGMENTY** — mimo metody `CreateDataSegment` w XML: przy
   wersji automatycznej identyfikator z długim ciągiem cyfr koduje się taniej, więc treści tej samej
   długości dostają RÓŻNE wersje (zmierzone 2026-09-23: 10 000 kuponów 56 B, część w wersji 5 zamiast 6).
   Stała geometria wymaga `requestedVersion` wymuszonego; bramka pojemności ma liczyć najgorszy
   przypadek — identyfikator bez cyfr (same `f`), nie `Guid.Empty` (same zera = najtańsze kodowanie).
2. **System.Text.Json parsuje `Guid` wyłącznie w zapisie „D”** (36 znaków z myślnikami). Pole `Guid?`
   w DTO żądania przy wysłaniu zapisu „N” (32 znaki) kończy się 400 przy wiązaniu modelu — kontrakt
   musi przyjąć `string` i parsować `Guid.TryParseExact(value, "N", …)`.

**Why:** obie przesłanki szły do briefów jako fakt; pierwsza przepuściłaby bramkę startu dla adresów
59–60 B, które nie mieszczą się w wersji 6, druga zepsułaby naliczenie po skanie.

**How to apply:** liczbę pojemności zawsze wyprowadzaj koderem na prawdziwej treści (bramka startu
w ZebraniBE robi to `ReceiptCodeQrEncoder.RequiredVersion`), nie z tabeli przepisanej do dokumentu.
Przy zmianie zapisu identyfikatora sprawdź, czy backend dostaje go jako `Guid` w JSON. Powiązane:
[[questpdf-pulapki-fontu-i-rozstrzelenia]], [[brief-nie-awansuj-jednego-pomiaru-na-regule]].
