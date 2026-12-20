---
name: flow-filmy-720p-lokalny-upscale
description: Google Flow — filmy pobierać w 720p i skalować lokalnie; 1080p z Flow migocze; H.264 stabilniejszy od VP9
metadata:
  node_type: memory
  type: reference
  originSessionId: 941510b1-a621-484c-894a-6153f8557fe3
  modified: 2026-12-09T11:32:54.807Z
---

Filmy z Google Flow (konto dtcodepl, Omni 1.2 Flash) pobieraj w **720p (oryginał)**. Wariant „1080p powiększony” migocze na nieruchomej trawie i szronie: PSNR kolejnych klatek wynosi ok. 30 dB, a w 720p ok. 53 dB. Do 1080p skaluj lokalnie (lanczos + lekkie unsharp). Bezszwową pętlę robisz crossfade'em 1 s: [1 s, koniec] przenikasz w [0, 1 s].

Przy kodowaniu H.264 (x264 crf25) trzyma ok. 50 dB przy ~3 MB, a VP9 (libvpx) ok. 39 dB niezależnie od bitrate'u. MP4 stoi więc przed WebM. Telefon dostaje osobny plik 854×480 przez `<source media>`.

Model rzadko daje jeden czysty strzał: dorzuca obłoki przy sąsiednich lufach albo serię błysków. Klatki okna strzału sprawdzasz na stykówce przed użyciem (przy filmie „sezon” udało się w 1 z 4 prób, 2026-12-09).

**Why:** właściciel zgłosił „drgawki” w filmie 1080p z Flow; przyczyną był upscale Flow, nie kadr.
**How to apply:** przy każdym nowym filmie z Flow do MPLRT (tło strony głównej) i do innych projektów.
