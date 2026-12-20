---
name: test-zerowania-wymaga-zasianego-stanu
description: Test „X zeruje licznik/stan” przechodzi fałszywie, gdy stanu przed akcją nie było — wyrocznia Bug #2826 przeszła przez 4 recenzje, wyłapała to dopiero bramka Sol max (2026-10-26)
metadata:
  type: feedback
---

Bug #2826 (ZebraniBE): test B18 `OwnerPinChange_SingleActiveRecordTrusted_ClearsPairAndNumberCounters`
sprawdzał, że zmiana PIN-u zeruje licznik numeru (`StaffPhone`), ale licznika numeru w ogóle nie
zasiał — asercja „brak wiersza albo 0” była prawdziwa przed akcją. Przeszedł przez R1-T, R1-T2,
R1-T3 (Muse Spark `max`) i R2-BE (Wonder Full `max`); P2 zgłosiła dopiero bramka `gpt-6.1-sol` `max`.
Pierwsza poprawka też była zła: pomocnik `LockNumberAsync` robi `UPDATE` istniejącego wiersza,
więc na pustej tabeli nic nie zasiewał — trzeba było `SeedCounterAsync` (upsert).

**Why:** asercja stanu końcowego „zero/brak” jest spełniona trywialnie, gdy stan początkowy nie
istnieje; recenzent czyta asercję, nie sprawdza, czy arrange ją unieważnia.

**How to apply:** w briefie testera i recenzenta wyroczni żądaj dla każdego testu „zeruje / zdejmuje /
usuwa”: (1) asercji stanu NIEZEROWEGO po arrange, przed akcją; (2) pomocnika seeda, który tworzy
wiersz (upsert), nie tylko go zmienia. Pokrewne: [[brief-czerwony-test-tylko-dla-dowodu-poprawki]],
[[dotnet-przywrocenie-copy-item-zachowuje-mtime]].
