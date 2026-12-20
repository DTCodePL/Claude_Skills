---
name: formdata-blob-to-plik-nie-pole
description: "`formData.append(name, Blob)` tworzy część PLIKOWĄ — `form[\"name\"]` w ASP.NET jej nie widzi"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1abf6737-45f6-46ea-a8e1-513dc86ab556
  modified: 2026-09-10T00:42:01.140Z
---

W `multipart/form-data` część dołożona jako `Blob` (nawet z `type: 'application/json'`) jest
**plikiem**, nie polem. ASP.NET indeksuje `IFormCollection` przez `form["nazwa"]` wyłącznie po
POLACH — części plikowe siedzą w `form.Files` i pod tym indeksem są niewidoczne.

Objaw: `400` z komunikatem „brak części X" przy poprawnie zbudowanym, widocznym w DevTools
żądaniu `multipart/form-data` z tą częścią. Zmierzone na Zebrani:
`POST /api/onboarding/programs` → `ONBOARDING_PAYLOAD_REQUIRED`, mimo że część `payload`
w żądaniu była.

**Reguła:** JSON obok plików wysyłaj jako `formData.append('payload', JSON.stringify(dto))` —
zwykły string. `Blob` rezerwuj dla części, które NAPRAWDĘ są plikami.

**Dodatkowo — test potrafi utrwalić błędny kontrakt.** Spec asertował `payload instanceof Blob`
i `part.type === 'application/json'`, czyli sprawdzał dokładnie tę wadę i świecił na zielono,
podczas gdy zapis nie działał wcale. Kontrakt transportu weryfikuj po stronie SERWERA (kod
odczytu, nie nazwa nagłówka) — patrz [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]].
