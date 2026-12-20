---
name: skille-claude-ai-wylaczone-per-projekt
description: "W Zebrani FE/BE `.claude/settings.local.json` ma skillOverrides \"off\" dla 14 skilli z claude.ai; klucz musi mieć prefiks anthropic-skills:"
metadata:
  node_type: memory
  type: reference
  originSessionId: ebb20338-b74f-4115-8eb6-1b5809f368e2
  modified: 2026-11-04T23:55:11.488Z
---

Od 2026-11-05 `ZebraniFE` i `ZebraniBE` mają w `.claude/settings.local.json` (gitignorowany, obok `deniedMcpServers`) `skillOverrides` z wartością `"off"` dla 14 skilli synchronizowanych z claude.ai:
- duplikaty lokalnych: zebrani-design, dtcode-design, qasphere-test-generator;
- inne projekty: tachoping-design, ustawozerca-design, azure-devops-tachoping;
- nieużywane w DTCode: docs, docx, pptx, xlsx, pdf, morning, google-workspace, import-memory.

Celowo zostały włączone: deep-research, skill-creator, built-in-browser, chrome-browser, computer-use.

**Klucz musi mieć prefiks `anthropic-skills:`** — tak rejestr sesji nazywa te skille (`userSettings:anthropic-skills:deep-research`). Goły klucz `zebrani-design` wyłączyłby lokalny oryginał.

Alternatywa per workspace: `syncClaudeAiSkills: false` w `settings.local.json`. Blokuje i ukrywa wszystkie skille z claude.ai tylko w tym workspace, bez przenoszenia plików. Odrzucona, bo wyłączyłaby też deep-research.

Lista skilli ma budżet 1 % okna kontekstu. Przy przekroczeniu skraca opisy — części skilli z claude.ai widać wtedy bez opisu. Wyłączenie daje więc mniej tokenów niż ich surowa liczba, za to przywraca opisy pozostałym skillom.

Działanie sprawdza się w świeżej sesji przez `/skills` albo `/skill-doctor`. Związane: [[workerzy-indeks]].
