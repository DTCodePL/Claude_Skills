---
name: mplrt-panel-z-zebrani
description: "Panel redaktora MPLRT (logowanie, konta, layout, FE) implementujemy przez okrojenie i przeniesienie rozwiązań z Zebrani, nie od zera"
metadata:
  node_type: memory
  type: project
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-11-30T15:30:22.298Z
---

Damian, 30 listopada 2026, przy starcie implementacji panelu (layout #3241 i logowanie #3024 równolegle): „Tylko posiłkuj się architekturą i rozwiązaniami z zebranych. Bo tak naprawdę technicznie, logicznie tam jest wszystko związane z logowaniem itd, wystarczy to okroić, przenieść i dostosować. Tak samo rozwiązania FE itd”.

**Why:** Zebrani (ZebraniBE, ZebraniFE w `D:\projects\DTCode`) ma sprawdzone uwierzytelnianie, sesję, konta i wzorce frontendu; pisanie ich od nowa w MPLRT to zbędne ryzyko i koszt.

**How to apply:** w planie każdego PBI panelu MPLRT najpierw zebrać fakty o odpowiedniku w Zebrani (pliki, przepływ, testy) przez `zwiadowca` albo Gemini Hydrogen B/C; brief wykonawcy wskazuje dokładne pliki źródłowe do przeniesienia, co okroić (multi-tenant, programy lojalnościowe, płatności itp.) i jak dostosować do dokumentacji MPLRT. Dokumentacja MPLRT nadal rozstrzyga wymagania; Zebrani daje rozwiązanie techniczne. Powiązane: [[odpowiedzi-po-polsku]].
