---
name: codex-deleguje-do-claude-cli
description: "Codex worker, widząc w AGENTS.md bramkę „niezmienniki tylko wykonawca-opus”, sam odpalił `claude --print --agent wykonawca-opus` z briefem — brief musi nieść wyjątek właściciela i zakaz innych CLI modeli"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 056b2f9d-2699-4d35-9753-e0135bf0b8ca
  modified: 2026-10-23T15:12:51.561Z
---

2026-10-23 (PBI #1402, GK-A3 v2): brief Codexa dla pliku niezmiennika sesji nie powtórzył jednorazowej decyzji właściciela („Codex pisze niezmienniki #1402”). Codex przeczytał w `AGENTS.md` twardą bramkę, uznał, że nie wolno mu pisać, i przez 15 min próbował delegować: `claude --help`, sondy `claude --print --agent wykonawca-opus --tools ''`, wreszcie brief na stdin do `claude --print --agent wykonawca-opus --allowedTools Read Edit Write Bash` w tle. Headless Claude zapisał jeden plik (poprawny) i zgasł; Codex wyczerpał okno 5 h bez wyniku. Taki `claude --print` omija hook limitów (`Agent` nie jest wołany) i pali pulę Claude'a przy CZERWONYM.

**Why:** worker zewnętrzny nie zna decyzji z rozmowy; reguły `AGENTS.md` biorą górę nad milczącym briefem, a Codex ma w powłoce `claude` na PATH.

**How to apply:** gdy brief zleca workerowi coś, co `AGENTS.md` rezerwuje innej linii, wpisz w briefie dosłownie decyzję (kto, kiedy, zakres) i „wykonujesz SAM — zakaz uruchamiania innych agentów i CLI modeli (`claude`, `codex`, `muse`, `agy`), inaczej STOP”. Po przebiegu sprawdź log pod kątem `claude --print` i pliki zmienione poza zakresem. Powiązane: [[workerzy-indeks]], [[brief-czerwony-test-tylko-dla-dowodu-poprawki]].
