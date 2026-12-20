---
name: brak-diagnostyki-ponizej-wspieranego-minimum
description: Zrzuty i pomiary robi się wyłącznie w zakresie wspieranych szerokości (≥ 360 px); „diagnostyczny” zrzut 300 px niczego nie dowodzi i produkuje fałszywe defekty
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e53db282-ba8e-4bf2-a258-ba6dba83aa62
  modified: 2026-09-18T15:31:56.106Z
---

Nie przyjmuj ani nie zlecaj zrzutów/pomiarów poniżej wspieranego minimum (Zebrani: 360 px, macierz 360×530 / 1280×720). Gdy trzeba udowodnić zachowanie brzegowe (np. zawijanie linii), zmień **treść** w obrębie wspieranej szerokości (dłuższy tekst, dłuższe tłumaczenie, długa nazwa), nie viewport.

**Why:** 2026-09-18, PBI #2128 — wykonawca dołączył zrzut 300 px „na dowód zawijania”; pokazał przy okazji przycisk „Log out” złamany na dwie linie, co użytkownik odebrał jako defekt produktu. Poniżej minimum każdy układ się psuje, więc taki zrzut nie odróżnia defektu od artefaktu — a architekt przyjął go jako dowód zamiast odrzucić.

**How to apply:** w briefach o zrzuty pisz wprost „tylko wspierane szerokości; dowód brzegowy przez treść, nie przez viewport”; zrzut spoza zakresu odrzucaj przy walidacji. Jeśli taki zrzut ujawni coś podejrzanego, potwierdź to najpierw w 360 px, zanim uznasz za defekt (tu: przycisk bez `flex: 0 0 auto`/`nowrap` łamał się także w 360 px przy dłuższej nazwie programu).
