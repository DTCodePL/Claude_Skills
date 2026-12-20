---
name: research-cost-discipline
description: "Nie używać ciężkich rojów agentów do wąskich pytań faktograficznych — user ma limit 5h, który agenty spalają błyskawicznie"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: dc044ce7-e19e-4202-a783-68097aefa3bf
  modified: 2026-07-20T03:00:45.687Z
---

Użytkownik ma **limit 5h**, który wielo-agentowe workflow spalają w całości. Zareagował ostro („twoje agenty wpierdoliły 100% limitu 5h, a efektów brak") po tym, jak uruchomiłem **trzy rundy** harnessu `deep-research` (216 agentów, ~9,4 mln tokenów) na pytania o stronę Kontakt — a konkretny deliverable (naprawiona makieta) wciąż nie istniał.

**Why:** deep-research (fan-out × 5 kątów × 3-głosowa weryfikacja adwersaryjna każdego twierdzenia) to armata na wróbla przy **wąskich pytaniach faktograficznych** typu „czy checkbox zgody RODO jest wymagany", „jak brzmi neutralna płciowo forma «zapoznałem się»". Te trzy obszary domknąłem później **trzema zwykłymi `WebSearch`** — w jednej wiadomości, za ułamek kosztu, z tą samą jakością odpowiedzi.

**How to apply:**
- Roje agentów rezerwować dla pytań **spornych, wielowątkowych, wymagających weryfikacji adwersaryjnej** (np. „czy mniej pól naprawdę zwiększa konwersję" — tam harness realnie obalił 14 popularnych mitów i to był jego zarobek).
- Wąskie pytania „jak brzmi X / czy X jest wymagane" → **bezpośredni `WebSearch`/`WebFetch`**, równolegle w jednej wiadomości.
- Gdy user mówi „dokończ research", **nie zakładać, że chce to samo narzędzie jeszcze raz** — dobrać najtańszą metodę do pozostałej luki.
- Po pierwszej rundzie ocenić **stosunek kosztu do plonu** (runda 1: 8 wniosków za 4,6 mln tokenów = sygnał, żeby zmienić metodę) i przerwać, zanim spali się budżet.
- Priorytet: **najpierw namacalny deliverable**, research tylko w ilości potrzebnej do podjęcia decyzji.

Powiązane: [[dtcode-design-preferences]], [[dtcode-figma-file]].
