---
name: muse-mcp-rekurencyjny-schemat-400
description: "Muse po tool_search ładuje schemat MCP z rekurencją ($ref) i API odrzuca cały przebieg błędem 400 bez ponowienia — brief Muse zakazuje MCP, gdy niepotrzebne"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 527b3d21-fae3-4c64-ba34-bcb380bb076e
  modified: 2026-11-02T20:17:49.059Z
---

Natywny Muse (Spark 1.3 `max`, `-Access write`, host Windows; 2026-11-02, przebieg `spark-20261102-201314-34364`, brief QA Sphere dla Bugów #2406–#2448) padł po 200 s z błędem `API error 400 … Recursive JSON schemas are not currently supported (invalid_request_error)`, `failure_retryable: false`. Ostatnie wywołania przed błędem w `session.jsonl` to dwa `tool_search`: worker załadował odroczone narzędzia MCP, a co najmniej jedno ma schemat z `$ref` wskazującym na samo siebie. Takim kandydatem jest `azure-devops` `wit_work_item_write` (`updates[].value` → `$ref` do siebie). Następne żądanie do modelu niosło ten schemat i zostało odrzucone w całości. Cała praca przebiegu przepadła; zostały tylko pliki, które zdążył zapisać.

**Why:** schemat narzędzia trafia do każdego kolejnego żądania modelu. Jeden rekurencyjny schemat kończy przebieg, a wrapper nie ma tu czego ponowić.

**How to apply:**
- Brief Muse, który nie potrzebuje MCP, mówi wprost: „Nie używaj żadnych narzędzi MCP i nie wołaj `tool_search`”.
- Dane z ADO czy QA Sphere podajesz w plikach, np. `context.json` z `qas.py context`.
- Brief, który MCP potrzebuje (ADO, QA Sphere), wymienia narzędzia z nazwy. Po porażce 400 tego typu sprawdź `payload_type` i ostatnie wywołania w `~/.local/share/muse/sessions/RRRR/MM/DD/<workerSessionId>/session.jsonl`.
- Ponowienie z zakazem MCP to ponowna kwalifikacja tej samej linii, nie zmiana linii.

Powiązane: [[muse-natywnie-na-windows]], [[workerzy-indeks]].
