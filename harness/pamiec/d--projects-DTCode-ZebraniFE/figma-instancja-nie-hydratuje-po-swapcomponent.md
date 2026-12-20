---
name: figma-instancja-nie-hydratuje-po-swapcomponent
description: Po swapComponent instancja ma pustą listę dzieci na trwałe — pętla kolorująca wektory przechodzi po pustce i nie zgłasza błędu; czytaj przez clone
metadata: 
  node_type: memory
  type: reference
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T20:16:10.986Z
---

Po `swapComponent` instancja **nie materializuje dzieci** — `children.length === 0` natychmiast, po `getMainComponentAsync()`, po `query()`, **i w kolejnych, osobnych uruchomieniach skryptu** — podczas gdy jej komponent główny ma wektory. `clone()` hydratuje normalnie.

Zmierzone 2026-08-23 przy migracji ikon: krok „przypisz token wszystkim wektorom po podmianie" **przechodził po pustej liście, kończył się sukcesem i nie robił nic**. Efekt: 22 ikony wyszły czarne i niezwiązane, a skrypt zaraportował zielono.

**To samo zjawisko dotyczy geometrii.** `resize()` na węźle **wewnątrz** instancji jest po cichu ignorowany, gdy rozmiar slotu narzuca komponent zdalny — 10 prób, 10 rozmiarów niezmienionych, zero błędów. Zmierzone 2026-08-23 na ikonach w `Button`. Zasada ogólna dla tego pliku: **zapis potrafi przejść, nie zachodząc.**

**Why:** to nie jest znane leniwe ładowanie, które znika po `getMainComponentAsync` — patrz [[figma-dzieci-instancji-ladowane-leniwie]]. Tamto ustępuje; to nie. Każdy zapis idący „w dół" świeżo podmienionej instancji jest więc bezgłośnie pomijany, a audyt sprawdzający tylko brak wyjątków tego nie złapie.

**How to apply:**

1. Odczyt „przed" i „po" rób **przez `clone()`** świeżo podmienionej instancji, nie przez nią samą.
2. **Po każdym zapisie koloru weryfikuj odczytem i ponawiaj dla nieudanych.** Weryfikacja po zapisie musi być krokiem obowiązkowym, nie domyślnym — bez niej awaria jest niewidoczna.
3. Sprawdź, czy koloru w ogóle trzeba dotykać: bywa **domyślną wartością komponentu, a nie nadpisaniem instancji**, i wtedy podmiana wstecz przywraca oryginał co do stylu i zmiennej.
4. **Nośnikiem koloru bywa styl, nie zmienna** — w audytowanej próbie 24% wektorów niosło styl (`S:…`) rozwiązujący się dopiero do zmiennej. Przepisanie samej zmiennej gubi styl. Odczytaj, czym był, i tym samym przywróć.
5. **Styl NIE znaczy „nie reaguje na motyw".** Zmierzone 2026-08-23: wszystkie style paint w tym pliku (`Light/Forms/Background`, `Light/Text/Secondary-Text`, `Light/Utility/Primary`…) mają **painty związane ze zmiennymi**, więc styl jest opakowaniem na token i przełącza się z motywem — **mimo prefiksu `Light/` w nazwie**. Nazwa popycha ku złej odpowiedzi: przyjęcie, że styl zamraża motyw, kazałoby zbudować osiem komponentów zamiast czterech. **Sprawdzaj, czy styl niesie zmienną**, zamiast wnioskować z jego nazwy.

Powiązane: [[figma-zamrozony-czarny-fallback]], [[zebrani-dwie-biblioteki-ikon-inna-konwencja-pudelka]], [[figma-render-nie-jest-dowodem]].
