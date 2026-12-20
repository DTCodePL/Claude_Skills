---
name: praca-w-tle-bez-czekania
description: "Gdy agent/worker pracuje w tle — rób niezależne kroki (rejestr, raport, przygotowanie), a status mów jako „wznowię sam po powiadomieniu”, nie „czekam”"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 2833ac78-2034-48e6-bf86-051850938c58
  modified: 2026-12-20T21:08:01.267Z
---

Gdy w tle pracuje subagent albo worker, nie kończ tury samym „czekam na X”. Najpierw zrób wszystko, co od niego nie zależy (wpis do rejestru, szkic raportu, brief kolejnego kroku, sprawdzenie CI), a w statusie napisz wprost, że wynik obudzi sesję automatycznie i odbiór ruszy sam.

**Why:** 2026-12-20 właściciel musiał trzy razy pisać „ok, działaj dalej” i zapytał, czemu sam stopuję pracę — wiadomości kończące się na „czekam” wyglądały jak zatrzymanie, a rejestr i raport czekały bez potrzeby.

**How to apply:** przed zakończeniem tury z pracą w tle sprawdź listę kroków: czy jest coś niezależnego (dokumentacja, rejestr, przygotowanie sondy/briefu)? Zrób to. Status jednym zdaniem: co biegnie i co zrobię po powiadomieniu. Powiązane: [[nie-czekaj-na-reset-zmien-silnik]].
