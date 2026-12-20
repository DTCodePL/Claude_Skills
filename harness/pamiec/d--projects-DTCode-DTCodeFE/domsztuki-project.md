---
name: domsztuki-project
description: "Strona Dom Sztuki Koszalin (DomSztukiFE, PR #1) — stan na 2026-09-24, co czeka, i znany defekt odtwarzania wideo, który DTCodeFE ma nadal"
metadata:
  node_type: memory
  type: project
  originSessionId: 63e1bf5b-b9ee-4f97-91cb-22067bd679b7
  modified: 2026-10-05T10:24:20.342Z
---

Strona pracowni ceramicznej Dom Sztuki Koszalin (Kinga Lewińska-Tuńska, JDG „Lewińska Ceramics”, NIP 6692593343, Andersa 24 lok. 207, 75-626 Koszalin) zbudowana 2026-09-23/24 w `D:\projects\DTCode\DomSztukiFE`, repo prywatne `DTCodePL/DomSztukiFE`, PR #1 (`feature/strona-dom-sztuki` → `main`). Bez BE, tylko `pl`, SSG, nginx w Dockerze, deploy na mikr.us przez GitHub Actions (cron 04:30 UTC, pominięty dopóki `vars.MIKRUS_HOST` puste).

**Czeka:** domena (`SITE_URL`, dziś placeholder `https://domsztuki.example`), wybór serwera mikr.us, sekrety repo, odpowiedzi Kingi (`docs/pytania-do-kingi.md`, m.in. Behold dla feedu IG — Q-14), zadanie 15 planu (transkodowanie, postery, token DI dla `cinematicAssets` + testy backdropu z wideo).

**Filmy (2026-09-24):** 8 surowych klipów w `DomSztukiFE/filmy/` (1080p, 8 s, 24 fps, z audio). Studio na Quality (Klatki start=koniec), Evening na Quality (sam prompt), Glazing i Gruda na Fast — Veo 3.1 Quality nie przyjmuje Składników. Uwagi do Zad. 15: Evening desktop pętla tylko z ~0–6,5 s (w ostatniej sekundzie dłoń zjeżdża z miski); Gruda desktop pętla z ~0–5,75 s (potem zmienia rękę i przesuwa się w prawo); Glazing desktop ma etykietę z literami na słoiku w 1. i ostatniej sekundzie — Damian świadomie zaakceptował, wpisać do raportu jako odstępstwo; Glazing mobile — smuga na listkach pod koniec, crossfade wystarczy; Gruda mobile — powtórzona z poprawionym promptem (oczy otwarte), pętla z okna 4–8 s. Wszystkie uwagi są w aneksie `task-15-brief.md`; Zad. 15 zlecone wykonawcy 2026-09-24 — raport w `task-15-report.md`, commit robi architekt.

**Runda poprawek Z15 (2026-09-24, `task-15-fix-brief.md` → `task-15-fix-report.md`):** Studio z Flow drgało (±0,8 px/kl, Damian: „drga jak pojebany") — zatwierdził stabilizację `vidstab tripod + hqdn3d=0:0:8:8` zamiast nowej generacji; DomSztukiFE przechodzi na same MP4 (WebM VP9 odbiegał od MP4 w 2 z 3 klatek, odchylenie PSNR 2–6 dB, także w świeżych kodowaniach libvpx). **DTCodeFE ma ten sam pipeline WebM-first — do sprawdzenia tą samą metodą** (PSNR WebM↔MP4 po `setpts=N/24/TB`). Plakaty `-v01` są wersjonowane (`.gitignore` poprawiony), `build-images.mjs` ma wywalać build przy braku `-v01`. Przed commitem: walidacja raportu, commit na gałęzi PR #1 (push dopiero na prośbę).

**Scenariusz Studio przepisany (2026-09-24, commit 6b8915b):** przyczyna drgań i artefaktów w 1. generacji — prompt kazał ruszać firanką, smugą słońca i pyłkami, a przy klatce start=koniec model przesadzał (firanka wydymała się do pokoju, plamy światła i „gotujący się” parapet). Nowy prompt: cinemagraph, jedyny ruch = dolna krawędź firanki o kilka cm, światło stałe, reszta nazwana i zamrożona; plan B bez klatki końcowej. Jeśli Damian wrzuci nową wersję Studio — obróbka jak w Z15 (stabilizacja zostaje jako siatka bezpieczeństwa).

**Z15 zamknięte — commit `3389477`, na `main` przez merge `502f0d2` (push 2026-09-24 na prośbę Damiana; PR #1 był już scalony wcześniej, zdalna gałąź feature zostaje 2 commity w tyle):** Studio desktop = nowa generacja z 12:08 (też miała mikrodrganie 1,27 px/kl na regałach → stabilizacja → 0,09), Studio mobile = 1. generacja stabilizowana; same MP4; testy 263/263, build OK, przycisk pauzy 44×44.

**Strona działa (stan 2026-09-25):** https://www.domsztukikoszalin.pl (i bez www) — mikr.us za Cloudflare; od 2026-09-25 jest trzecim projektem w sekcji „Zbudowane w DTCode” na dtcode.pl. Wzmianki o placeholderze `SITE_URL` i „czeka domena” wyżej są nieaktualne.

**Nowa strona (2026-10-05):** klient ma teraz https://domsztuki.art — inna, jasna strona jednostronicowa (statyczny HTML, kotwice Realizacje/Warsztaty/Przestrzeń/Kontakt, dialog „Warsztaty na zamówienie”, stopka „Realizacja dtcode.pl”), niezbudowana z repo DomSztukiFE. Na dtcode.pl karta projektu wskazuje domsztuki.art, a stare zrzuty z domsztukikoszalin.pl zostały usunięte (decyzja usera). Stara domena 2026-10-05 nadal odpowiadała 200.

**Why:** kolejna sesja może zacząć od „wdróż” albo „wrzuciłem filmy” bez kontekstu.

**How to apply:** ledger i raporty etapów są w `DomSztukiFE/.superpowers/sdd/2026-09-23-dom-sztuki-strona/` (gitignored). Przy pracy nad DTCodeFE pamiętaj: `public/cinematic/services/cinematic-playback.ts` ma 2 wyścigi naprawione w DomSztukiFE (oczekujące `play()` po zmianie warunków → stan Playing; późny `canplay` ignoruje reduced-motion) — sprawdzić i przenieść poprawkę. Powiązane: [[mobile-must-be-flawless]], [[reviewer-trial-log]].
