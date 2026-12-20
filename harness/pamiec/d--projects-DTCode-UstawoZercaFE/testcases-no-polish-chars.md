---
name: testcases-no-polish-chars
description: "When creating test cases, never use Polish diacritics — plain ASCII only"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e221c095-3321-4b22-a996-1e0b0d356173
---

When creating test cases (e.g. in QA Sphere / via the test-case generator), **do not use Polish diacritic characters** (ą ć ę ł ń ó ś ź ż and uppercase). Write the content in plain ASCII (e.g. "Utworz konto", "haslo", "e-mail zajety").

**Why:** the user explicitly requires it; Polish characters cause encoding/import problems in the test tooling (see [[qasphere-gotchas]] — "no PL chars").

**How to apply:** strip/transliterate Polish diacritics in every test-case title, step, input data, and expected result before creating them. This is about the test-case content itself — it does **not** change the app's i18n strings, which stay fully Polish with diacritics.
