---
name: bash-heredoc-zjada-odwrotne-ukosniki
description: "Cytowany heredoc w narzędziu Bash na tym stanowisku redukuje `\\\\` do `\\`, psując JSON i ścieżki Windows"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 51606b39-1aad-4341-b08f-d66486e225bd
  modified: 2026-09-02T19:22:35.101Z
---

Narzędzie Bash (Git Bash na Windows) **zjada jeden poziom odwrotnych ukośników nawet
w heredocu cytowanym** (`<<'EOF'`), który z definicji nie powinien nic interpretować.

Objaw: `"Data Source=localhost\\SQLEXPRESS"` zapisuje się jako `localhost\SQLEXPRESS`
i plik przestaje być poprawnym JSON-em (`Invalid \escape`). To samo dotyczy skryptów
Pythona przekazywanych heredocem — Python dostaje `'\SQLEXPRESS'` i sypie
`SyntaxWarning: invalid escape sequence`, więc naprawa „przez podwojenie" też nie działa.

**Jak obejść:** nie umieszczaj literalnych odwrotnych ukośników w treści heredoca.
W Pythonie buduj je z `chr(92)`. Dla plików z dużą ilością cudzysłowów i nawiasów
klamrowych (np. kod C#) heredoc bywa też błędem składni powłoki — wtedy użyj narzędzia
Write zamiast walczyć z cytowaniem.

Sprawdzone 2026-09-02 przy `ZebraniBE/appsettings.json`. Kodowanie UTF-8 i polskie
diakrytyki działają bez zarzutu — problem dotyczy **wyłącznie** odwrotnych ukośników.
