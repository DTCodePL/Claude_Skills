---
name: figma-konsument-zwraca-migawke-publikacji
description: "Odczyt zmiennej przez plik konsumujący zwraca migawkę z ostatniej PRZYJĘTEJ publikacji, nie żywą bibliotekę — dwa pliki dają dwie różne wartości bez żadnego błędu"
metadata:
  node_type: memory
  type: reference
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T22:25:45.874Z
---

**Wartość zmiennej odczytaj w pliku BIBLIOTEKI, nigdy w pliku konsumującym.** `importVariableByKeyAsync` wywołane w konsumencie zwraca **lokalną migawkę z ostatniej przyjętej publikacji**, a nie bieżący stan biblioteki. Rozjazd jest bezgłośny — żadnego błędu, żadnego ostrzeżenia, obie wartości wyglądają na prawdziwe.

Zmierzone 2026-08-24: `Semantic/text/{severity}-text` w bibliotece `ngiTFSOqqH6zqnAGKZT3pd` = **800/300**, a w pliku produktu `ZvXQhQILd9smr1Q1Gnzn5F` = **700/400** (migawka sprzed 2026-08-23). Dwaj wykonawcy odczytali „tę samą" zmienną i podali sprzeczne wartości; różnica była w pliku, nie w metodzie ani w czasie.

**Jak to rozpoznać:** w konsumencie identyfikator kolekcji ma postać `VariableCollectionId:<key>/<lokalne-id>` — ten drugi człon to numer migawki. W bibliotece identyfikator jest czysty (`VariableCollectionId:1569:11933`).

**Skutek uboczny wart osobnej uwagi:** jeśli konsument widzi starą wartość, to **makiety w pliku produktu renderują się na starych tokenach**, choć biblioteka jest już poprawna. „Biblioteka jest w porządku" nie znaczy „ekrany wyglądają poprawnie" — potrzebna jest publikacja i przyjęcie aktualizacji w konsumencie.

**Druga pułapka z tej samej rodziny — OPIS WYRAŻAJĄCY RELACJĘ psuje się po cichu.** Pięć zmiennych `text/*` niosło w `description` zdanie o tym, że token ma **tę samą wartość** co odpowiadający mu `utility/*-background` (stopień 700). Opis nie podawał stopnia `text/*` wprost — twierdził o **równości**. Dopiero złożenie tego z prawdziwym faktem (`utility/*` faktycznie stoi na 700) dawało fałszywy wniosek: „więc `text/*` też jest 700".

Stąd reguła szersza niż „opisy się starzeją": **nie opisuj tokenu przez relację do innego tokenu.** Relacja psuje się, gdy zmieni się **dowolna z jej stron** — a wtedy nikt nie poprawia tego opisu, bo nikt nie edytuje tego tokenu. Opis podający **własną wartość wprost** starzeje się tylko razem z nią, czyli w chwili, w której i tak się go dotyka. Najtrwalszy jest opis **czysto rolowy**, bez żadnej wartości: `Semantic/text/accent` przetrwał zmianę Jade 500 → 600 bez stania się fałszem właśnie dlatego, że stopnia nie wymieniał — i to jest argument, żeby stopnia mu NIE dopisywać.

**Doprecyzowanie granicy (2026-08-24):** zakaz nie obejmuje każdej wzmianki o innym tokenie. **Wolno nazwać partnera, nie wolno cytować jego wartości.** „Etykietę na tej powierzchni niesie `text/on-inverse`" to informacja o **roli** — nie zestarzeje się, gdy zmieni się stopień którejkolwiek strony. „Ma tę samą wartość co `utility/*-background` (stopień 700)" to informacja o **wartości** — i to ona pogrążyła pięć opisów. Unikaj też orzekania o **liczności klasy** („jedyna powierzchnia, która…") — to stwierdzenie o reszcie skali, więc psuje je powstanie drugiego takiego tokenu; pisz o zachowaniu TEGO tokenu i o tym, że jest zamierzone.

Do tego dochodzi zwykłe starzenie: stara migawka i stary opis to **jedno źródło, nie dwa** — ich zgodność wygląda na potwierdzenie krzyżowe, a jest tautologią.

**Why:** to najkosztowniejszy wariant, bo produkuje raport, który jest wewnętrznie spójny i całkowicie fałszywy. Na jego podstawie napisałem dokument decyzji twierdzący, że biblioteka jest regresją wobec własnej zatwierdzonej decyzji — podczas gdy była z nią zgodna.

**How to apply:**

1. **Czytaj plik biblioteki.** Jeśli musisz czytać przez konsumenta, powiedz to wprost i oznacz wynik jako „stan migawki", nie „stan biblioteki".
2. **Kontrola musi móc się zapalić.** Wykonawca dobrał jako kontrolę `primary-text`, dodany *przed* ostatnią publikacją — więc zgadzał się w obu plikach i z definicji nie mógł wykryć nieświeżej migawki. **Kontrolę wybieraj spośród wartości zmienionych NAJPÓŹNIEJ**, inaczej testujesz tylko to, że dwie kopie tej samej starości są jednakowe. To ta sama zasada co kontrola negatywna przy wartowniku parzystości — patrz [[brief-nie-awansuj-jednego-pomiaru-na-regule]].
3. **Zbieżność dwóch sygnałów sprawdź na wspólne pochodzenie**, zanim uznasz ją za potwierdzenie.

Pokrewne: [[zebrani-figma-file-layout]], [[skill-tokens-are-stale]], [[zebrani-warstwa-semantyczna-w-bibliotece]]
