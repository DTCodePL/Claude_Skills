---
name: figma-views-start-from-layout-instance
description: "Każdy nowy widok w pliku Figma Zebrani.pl zaczyna się od instancji zestawu wariantów Layout/*, nigdy od ręcznie odtworzonego headera czy stopki"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 256deec1-56c6-4562-a40a-0a4f35f3ae17
  modified: 2026-08-03T19:27:46.402Z
---

Nowy ekran w pliku Figma Zebrani.pl powstaje **jako instancja właściwego zestawu wariantów `Layout/*`**, a własna treść trafia wyłącznie do slotu treści. Nigdy nie odrysowuj headera, stopki ani szuflady ręcznie — nawet „tylko na potrzeby tej makiety".

**Why:** Reguła [[primeng-first-in-figma]] mówiła dotąd tylko o atomach (Input, Button, ikony), a [[zebrani-figma-file-layout]] jest inwentarzem, nie nakazem — więc formalnie nic nie blokowało zbudowania własnego navbara przy nowym ekranie. Shell layoutu jest jednak wiążący (`UI-LAYOUT`, `UI-LAYOUT-PUBLICZNY` zatwierdzone 2026-08-03, patrz ): kopia rozjeżdża się przy pierwszej zmianie w oryginale i cicho zamraża nieaktualny układ. Instancja propaguje zmianę do wszystkich ekranów, kopia nie.

**How to apply:** Bierz gotowe węzły zamiast szukać za każdym razem: `Layout/Public/Desktop` (`62:2057`), `Layout/Public/Mobile` (`161:3630`), `Layout/Public/Mobile/MenuDrawer` (`162:2966`); składowe `Header` (`53:517`), `Footer` (`155:792`), `Drawer` — strona `Components`. Stan (motyw, `Auth`, aktywna pozycja) ustawiaj **właściwościami wariantu instancji**, nie nadpisaniem warstw w środku. Widok robisz od razu w parze **desktop + mobile** — mobilny odpowiednik nie dziedziczy po desktopowym. Gdy dla danego obszaru shell jeszcze nie istnieje (`logged`, `staff`), najpierw zbuduj komponent layoutu, dopiero potem ekran; nie zaczynaj od ekranu z zamiarem „wyciągnięcia layoutu później".
