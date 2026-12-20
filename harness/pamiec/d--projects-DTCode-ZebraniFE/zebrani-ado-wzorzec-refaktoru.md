---
name: zebrani-ado-wzorzec-refaktoru
description: "PBI refaktoru w ADO Zebrani.pl — pełna instrukcja w opisie PBI (z kodem docelowym), tylko task FE, bez BE/DB/Figma/Manual/E2e"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 23e454b7-ade8-4fc9-8725-3bbbdf7e1b26
  modified: 2026-10-05T15:10:29.664Z
---

2026-09-29, PBI 2460 (refaktor fokusu i nazw `FieldTree`): założyłem go trybem B skilla
`azure-devops-zebrani` — opis PBI pisany pod testera, instrukcja w tasku FE, komplet sześciu tasków.
Użytkownik odrzucił oba: „w tym PBI w ogóle nie dałeś info z pliku preview, a mamy praktycznie
wymyślone, jak to zrobić” oraz „taski BE, DB są bez sensu, bo to refaktor; manual/E2e — czy to
w ogóle testowalne”.

**Why:** przy refaktorze PBI JEST specyfikacją techniczną — właściciel otwiera PBI, nie task. Tester
nie ma czego sprawdzić, skoro zachowanie się nie zmienia, a taski „Nie dotyczy” to szum na tablicy.
W ZebraniFE nie ma zestawu E2e w repo (brak Playwrighta w `package.json`).

**How to apply:** dla refaktoru bez zmiany zachowania: opis PBI = pełna instrukcja (stan wyjściowy,
decyzje, kroki, **pełna treść plików docelowych**, gdy istnieje podgląd — podgląd niezacommitowany
nie istnieje dla wykonawcy), kryteria akceptacji techniczne; jeden task FE (albo BE) z krótkim opisem
„całość w PBI”, bez kopii specyfikacji. Obserwowalne zachowanie przypnij testami jednostkowymi pisanymi
PRZED refaktorem (zielone na starym kodzie, bez zmiany asercji po) — to zastępuje test ręczny.
Zbędne taski: stan `Removed` + `System.History` z powodem (odwracalne).

2026-10-05, PBI 2701/2702 (npm audit / npm outdated): ten sam wzorzec dotyczy **aktualizacji
zależności**. Użytkownik: „tam tester raczej nie ma nic do roboty, zrób tylko niezbędne taski”.
Bez sekcji „dla testera” w opisie; zamiast niej zdanie „Bez testera — po akceptacji PBI idzie
od razu do Done, nie do Ready for tests”. Weryfikację ręczną (np. karta testowa Stripe) robi
wykonawca, nie tester. Formatowanie HTML:
[[ado-opis-html-bez-ukosnikow]]; samowystarczalność: [[ado-zadanie-musi-byc-samowystarczalne]];
inny odstępstwo od skilla: [[zebrani-ado-wzorzec-pomyslu]].
