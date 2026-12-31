---
name: brief-klauzula-stopu-musi-byc-zawezona
description: "Klauzula \"zatrzymaj sie przy blednej przeslance\" bez zawezenia blokuje raport na numerze ustepu; wymuszaj tez zapis przyrostowy"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5a275307-0f6e-4ff6-8ceb-a9e60b7b0c18
  modified: 2026-12-21T16:40:23.334Z
---

Obowiązkowa klauzula z `CLAUDE.md` — „Jeśli któreś założenie jest błędne, ZATRZYMAJ SIĘ
i zgłoś to" — **wyzwala się za często u workerów zewnętrznych**. 2026-09-09 Codex `sol`
zatrzymał research prawny **dwa razy z rzędu**: raz słusznie (obalił trzy przesłanki, w tym
mój błąd w powołaniu przepisu), drugi raz **na samym numerze ustępu** — `art. 17 ust. 1`
zamiast `ust. 2–4`. Poprawka redakcyjna, zero wpływu na wynik, a raport nie powstał.

**Why:** klauzula nie rozróżnia „przesłanka fałszuje wynik" od „powołanie jest nieprecyzyjne".
Worker traktuje oba tak samo, bo brief każe mu tak traktować. Koszt: cały przebieg i cała
wiadomość z limitu, bez żadnego produktu.

**How to apply:** zostaw klauzulę, ale **zawęź ją w briefie**: zatrzymaj się wyłącznie, gdy
błędne założenie zmieniałoby **wynik**; nieścisłości redakcyjne (jednostka redakcyjna przepisu,
nazwa aktu, sformułowanie pytania) worker ma **poprawić sam** i odnotować w sekcji końcowej.
Dopisz też listę przesłanek już obalonych w poprzednich przebiegach — inaczej kolejny worker
zgłosi je ponownie.

Druga pułapka z tej samej sesji: przy 9 pytaniach badawczych `sol` **wyczerpał kontekst
dokładnie w chwili zapisu** (`context compacted`, potem wyjście 255) — analiza domknięta,
plik nigdy nie powstał. Dlatego w briefie każ **utworzyć plik ze szkieletem sekcji na początku
i uzupełniać go stopniowo**, zakaż cytowania długich fragmentów źródeł i podaj limit objętości.

**Powtórka 2026-12-21:** Codex `gpt-6.2-sol` `medium`, brief „raport Markdown → jeden plik HTML”:
dwa STOP-y po ~24 s, oba trafne, ale drobne (numer sekcji w odsyłaczu, „zamyka” vs „dotyczy”,
jedno niejasne zdanie źródła). Dopiero trzeci przebieg z dopisanym progiem („STOP tylko, gdy
rozbieżność uniemożliwia wynik zgodny ze źródłem; resztę rozstrzygnij i wypisz”) dał plik
(6,2 min). Próg wpisuj **od pierwszej wersji briefu**, także przy zadaniach prezentacyjnych.

Pokrewne: [[wykonawca-moze-zlecic-zadanie-dalej]], [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]],
[[spark-obcina-plik-regul-powyzej-64kb]].
