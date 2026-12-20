---
name: gemini-figma-mcp-nazwa-serwera
description: "W agy (konto A) Figma MCP widać jako serwer `figma_figma`, nie `figma`; brief Figmy dla Gemini podaje tę nazwę albo nazwy narzędzi bez serwera"
metadata:
  type: reference
---

Sonda 2026-12-20 (Helium `low`, konto A, `-Access write`, 13 s) po zalogowaniu Figmy w agy przez właściciela: `whoami` OK (plan pro), `get_metadata` pliku Zebrani `ZvXQhQILd9smr1Q1Gnzn5F` węzeł `2781:80` OK („Akcje”, frame), `use_figma` dostępne. Worker zgłosił w sekcji „co błędne”, że serwer MCP nazywa się w jego środowisku `figma_figma`, choć w `~/.gemini/config/mcp_config.json` wpis to `figma`.

**W briefie Figmy dla Gemini:** nazywaj narzędzia (`get_design_context`, `get_metadata`, `use_figma`) bez nazwy serwera albo podaj `figma_figma`, żeby worker nie szukał nieistniejącego serwera. Dostęp i tak potwierdzasz sondą w sesji (twarda bramka Figmy) — logowanie wygasa.

Powiązane: [[brief-figma-rozpoznanie-zjada-kontekst]], [[gemini-recenzent-zgaduje-nazwy-plikow]].
